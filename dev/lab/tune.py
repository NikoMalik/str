#!/usr/bin/env python3
"""Portfolio compiler-profile auto-tuner across lab hosts.

Runs multi-variant tournaments inside bench (--tune) on per-primitive slices
with background load + SMT, then writes statistically confirmed winners to
dev/profiles.json.

Examples:
    dev/lab/tune.py --hosts local,lab1,lab2 --runs 2 --apply
    dev/lab/tune.py --hosts local --slots strlen,strnlen,strcpy --runs 2
"""
import argparse
import json
import statistics
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(ROOT / 'dev'))

from opt.library import PUBLIC, read_configs, slot_target, unpadded
from opt.module import Module
from opt.profile import DEFAULT, diff_default, load_profiles, normalize

HOST_CONFIG = {
    'local': 'sse42_avx2_avx512_zmm_erms_amd',
    'lab1': 'sse42_avx2_erms',
    'lab2': 'sse42_avx2_avx512_erms_jcc',
    'lab3': 'sse42_avx2_erms',
}


def ensure_configs_include():
    p = ROOT / '.build' / 'configs.sk'
    if not p.exists():
        import rules
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(rules.make(ROOT))
    return [p]


def load_config_map():
    m = Module(ROOT / 'dispatch.sk', 'sse2', {'STR_TEST': '1'}, includes=ensure_configs_include())
    configs, _, _ = read_configs(m)
    return {c.name: c for c in configs}


def profile_key(config_name, sym_name):
    return '%s.%s' % (config_name, unpadded(sym_name))


def active_entries(configs, hosts, slots):
    """Map host -> list of (slot, full_sym, prof_key, is_jcc)."""
    out = {}
    for h in hosts:
        cname = HOST_CONFIG[h]
        cfg = configs[cname]
        items = []
        for slot in slots:
            if slot not in cfg.slots:
                continue
            sym = cfg.slots[slot]
            full = slot_target(cfg, slot)
            pkey = profile_key(cname, sym) if slot in PUBLIC else ('jcc.' + unpadded(sym) if sym.endswith('_jcc') else sym)
            items.append((slot, full, pkey, sym.endswith('_jcc')))
        out[h] = items
    return out


def knob_portfolio(base_prof, is_jcc, is_evex):
    """Generate distinct optimization knob branches around base_prof."""
    b = normalize(base_prof)
    specs = []
    if not is_jcc:
        specs.append(('jcc64', {**b, 'jcc64': not b['jcc64']}))
    specs.append(('zlca', {**b, 'zero_lca': not b['zero_lca']}))
    if not is_jcc:
        specs.append(('zlca_j64', {**b, 'zero_lca': True, 'jcc64': True}))
    if is_evex:
        for km in ('off', 'loop', 'all'):
            if km != b['kortest']:
                specs.append(('k_' + km, {**b, 'kortest': km}))
    specs.append(('la32', {**b, 'loop_align': 32 if b['loop_align'] == 16 else 16}))
    specs.append(('mrg', {**b, 'merge_ret': not b['merge_ret']}))
    specs.append(('inc', {**b, 'inc_dec': not b['inc_dec']}))
    specs.append(('ivs', {**b, 'merge_ivs': not b['merge_ivs']}))
    return [{'name': name, **p} for name, p in specs]


def phase_portfolio(base_prof, is_jcc):
    """Sweep 64B entry phases (0/16/32/48) + jcc64 toggle on non-JCC hosts."""
    b = normalize(base_prof)
    out = []
    for ph in (0, 16, 32, 48):
        if ph != b['phase']:
            out.append({'name': 'p%d' % ph, **{**b, 'phase': ph}})
    if not is_jcc:
        for ph in (0, 16, 32, 48):
            out.append({'name': 'p%d_j%d' % (ph, int(not b['jcc64'])), **{**b, 'phase': ph, 'jcc64': not b['jcc64']}})
    return out


def parse_tune_run(path):
    """Parse T and W lines from a single bench --tune run."""
    res = {}
    for ln in Path(path).read_text().splitlines():
        if ln.startswith('T '):
            kv = dict(p.split('=', 1) for p in ln.split()[1:])
            slot = kv['slot']
            st = int(kv.get('stage', '1'))
            leader, cand = kv['leader'], kv['cand']
            # ratio_ppm is log(cand/leader); negative means cand is faster than leader.
            ratio = int(kv['ratio_ppm'])
            se = int(kv['se_ppm'])
            verdict = kv.get('verdict', '-')
            ent = res.setdefault(slot, {'base': None, 'stage1': {}, 'stage2_pairs': [], 'se1': {}, 'v1': {}})
            if st == 1:
                if ent['base'] is None:
                    ent['base'] = leader
                if leader == ent['base']:
                    ent['stage1'][cand] = ratio
                    ent['se1'][cand] = se
                    ent['v1'][cand] = verdict
            else:
                ent['stage2_pairs'].append((leader, cand, ratio, se, verdict))
        elif ln.startswith('W '):
            kv = dict(p.split('=', 1) for p in ln.split()[1:])
            slot = kv['slot']
            ent = res.setdefault(slot, {'base': None, 'stage1': {}, 'stage2_pairs': [], 'se1': {}, 'v1': {}})
            ent['winner'] = kv['winner']
            ent['best'] = kv['best']
            ent['decided'] = int(kv.get('decided', '0'))
    return res


def choose_winners(runs_data, variant_map, min_gain_ppm=3000):
    """Pick conservative winners across R repeated tune runs.

    variant_map: slot -> {full_cand_name: profile_dict}
    A variant beats base iff:
      - it is faster than base in ALL runs (all stage1 deltas < 0), AND
      - median improvement vs base >= min_gain_ppm (default 0.30%), AND
      - it was winner or best in >= ceil(R/2) runs (or decided in >= 1 run).
    """
    out = {}
    slots = sorted({s for rd in runs_data for s in rd})
    for slot in slots:
        vmap = variant_map.get(slot, {})
        base = next((rd[slot]['base'] for rd in runs_data if slot in rd and rd[slot]['base']), None)
        if not base:
            continue
        cands = {}
        wins = {}
        bests = {}
        decided = 0
        for rd in runs_data:
            if slot not in rd:
                continue
            ent = rd[slot]
            for c, d in ent['stage1'].items():
                cands.setdefault(c, []).append(d)
            w = ent.get('winner')
            b = ent.get('best')
            if w:
                wins[w] = wins.get(w, 0) + 1
            if b:
                bests[b] = bests.get(b, 0) + 1
            if ent.get('decided'):
                decided += 1
        nruns = len(runs_data)
        # Rank candidates by median delta vs base (most negative = fastest)
        ranked = []
        for c, ds in cands.items():
            if len(ds) < nruns or c not in vmap:
                continue
            med = statistics.median(ds)
            all_faster = all(d < 0 for d in ds)
            ranked.append((med, all_faster, wins.get(c, 0), bests.get(c, 0), c, ds))
        ranked.sort(key=lambda x: x[0])
        chosen = None
        if ranked:
            med, all_faster, wc, bc, c, ds = ranked[0]
            if all_faster and med <= -min_gain_ppm and (wc > 0 or bc >= (nruns + 1) // 2 or med <= -2 * min_gain_ppm):
                chosen = (c, med, ds, vmap[c])
        out[slot] = {'base': base, 'chosen': chosen, 'ranked': ranked[:3]}
    return out


def run_stage(tag, hosts, slots, variants_by_fn, variant_lookup, runs, min_gain_ppm):
    vpath = ROOT / '.lab' / tag / 'variants.json'
    vpath.parent.mkdir(parents=True, exist_ok=True)
    vpath.write_text(json.dumps(variants_by_fn, indent=2) + '\n')
    print(f'[{tag}] building bench with variants for {len(variants_by_fn)} functions...')
    subprocess.run([sys.executable, str(HERE / 'lab.py'), 'build', '--variants', str(vpath)], check=True)
    cmd = [sys.executable, str(HERE / 'run.py'), '--tag', tag, '--hosts', ','.join(hosts),
           '--runs', str(runs), '--only', 'tune', '--slots', ','.join(slots)]
    print(f'[{tag}] running: {" ".join(cmd)}')
    subprocess.run(cmd, check=True)
    results = {}
    for h in hosts:
        runs_data = []
        for r in range(runs):
            p = ROOT / '.lab' / tag / h / (f'r{r}' if runs > 1 else '') / 'out.txt'
            if not p.exists():
                p = ROOT / '.lab' / tag / h / 'out.txt'
            runs_data.append(parse_tune_run(p))
        results[h] = choose_winners(runs_data, variant_lookup[h], min_gain_ppm=min_gain_ppm)
    return results


def compact_profile(pkey, prof, phases_fallback):
    d = diff_default(prof)
    fb = phases_fallback.get(pkey)
    if prof['phase'] != fb['phase']:
        d['phase'] = prof['phase']
    return d


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--tag', default='tune1', help='base tag for .lab/<tag>_s1 and .lab/<tag>_s2')
    ap.add_argument('--hosts', default='local,lab1,lab2')
    ap.add_argument('--slots', default=','.join(PUBLIC))
    ap.add_argument('--runs', type=int, default=2)
    ap.add_argument('--stage', choices=['knobs', 'phase', 'all'], default='all')
    ap.add_argument('--min-gain-ppm', type=int, default=3500, help='minimum median gain (ppm) to override base')
    ap.add_argument('--apply', action='store_true', help='write winning profiles to dev/profiles.json')
    args = ap.parse_args()

    hosts = [h.strip() for h in args.hosts.split(',') if h.strip()]
    slots = [s.strip() for s in args.slots.split(',') if s.strip()]
    configs = load_config_map()
    profiles = load_profiles(ROOT)
    phases_path = ROOT / 'dev/phases.json'
    from opt.profile import Profiles
    phases_fallback = Profiles({k: {'phase': v} for k, v in json.loads(phases_path.read_text()).items()}) if phases_path.exists() else Profiles({})
    entries = active_entries(configs, hosts, slots)

    # Track current best profile per profile_key
    best_prof = {}
    for h in hosts:
        for slot, full, pkey, is_jcc in entries[h]:
            best_prof[pkey] = normalize(profiles.get(pkey))

    if args.stage in ('knobs', 'all'):
        variants_by_fn = {}
        lookup = {h: {} for h in hosts}
        for h in hosts:
            for slot, full, pkey, is_jcc in entries[h]:
                is_evex = 'evex' in full
                vlist = knob_portfolio(best_prof[pkey], is_jcc, is_evex)
                variants_by_fn[full] = vlist
                lookup[h][slot] = {'%s__v__%s' % (full, v['name']): normalize(v) for v in vlist}
        res1 = run_stage(args.tag + '_s1', hosts, slots, variants_by_fn, lookup, args.runs, args.min_gain_ppm)
        print('\n=== Stage 1 (Knobs) winners ===')
        for h in hosts:
            print(f'Host {h} ({HOST_CONFIG[h]}):')
            for slot, full, pkey, is_jcc in entries[h]:
                info = res1[h].get(slot)
                if not info:
                    continue
                ch = info['chosen']
                if ch:
                    cname, med, ds, prof = ch
                    best_prof[pkey] = prof
                    tag_v = cname.split('__v__', 1)[1]
                    print(f'  {slot:10s} -> {tag_v:10s}  med={med/1e4:+6.2f}%  runs={[round(d/1e4,2) for d in ds]}  {diff_default(prof)}')
                else:
                    top = info['ranked'][0] if info['ranked'] else None
                    top_s = f" (best {top[4].split('__v__')[-1]} {top[0]/1e4:+.2f}%)" if top else ''
                    print(f'  {slot:10s} -> keep base{top_s}')

    if args.stage in ('phase', 'all'):
        # Write temporary profiles so Stage 2 base_fn itself uses Stage 1 winners!
        tmp_profiles = ROOT / 'dev/profiles.json'
        orig_text = tmp_profiles.read_text() if tmp_profiles.exists() else '{}\n'
        merged = json.loads(orig_text) if orig_text.strip() else {}
        for pkey, prof in best_prof.items():
            d = compact_profile(pkey, prof, phases_fallback)
            if d:
                merged[pkey] = d
            else:
                merged.pop(pkey, None)
        tmp_profiles.write_text(json.dumps(dict(sorted(merged.items())), indent=2) + '\n')
        try:
            variants_by_fn = {}
            lookup = {h: {} for h in hosts}
            for h in hosts:
                for slot, full, pkey, is_jcc in entries[h]:
                    vlist = phase_portfolio(best_prof[pkey], is_jcc)
                    variants_by_fn[full] = vlist
                    lookup[h][slot] = {'%s__v__%s' % (full, v['name']): normalize(v) for v in vlist}
            res2 = run_stage(args.tag + '_s2', hosts, slots, variants_by_fn, lookup, args.runs, args.min_gain_ppm)
            print('\n=== Stage 2 (Phase + jcc64) winners ===')
            for h in hosts:
                print(f'Host {h} ({HOST_CONFIG[h]}):')
                for slot, full, pkey, is_jcc in entries[h]:
                    info = res2[h].get(slot)
                    if not info:
                        continue
                    ch = info['chosen']
                    if ch:
                        cname, med, ds, prof = ch
                        best_prof[pkey] = prof
                        tag_v = cname.split('__v__', 1)[1]
                        print(f'  {slot:10s} -> {tag_v:10s}  med={med/1e4:+6.2f}%  runs={[round(d/1e4,2) for d in ds]}  {diff_default(prof)}')
                    else:
                        top = info['ranked'][0] if info['ranked'] else None
                        top_s = f" (best {top[4].split('__v__')[-1]} {top[0]/1e4:+.2f}%)" if top else ''
                        print(f'  {slot:10s} -> keep base{top_s}')
        finally:
            if not args.apply:
                tmp_profiles.write_text(orig_text)

    if args.apply:
        prof_path = ROOT / 'dev/profiles.json'
        cur = json.loads(prof_path.read_text()) if prof_path.exists() and prof_path.read_text().strip() else {}
        for pkey, prof in best_prof.items():
            d = compact_profile(pkey, prof, phases_fallback)
            if d:
                cur[pkey] = d
            else:
                cur.pop(pkey, None)
        prof_path.write_text(json.dumps(dict(sorted(cur.items())), indent=2) + '\n')
        print(f'\nWrote {len(cur)} profiles to {prof_path}')


if __name__ == '__main__':
    main()
