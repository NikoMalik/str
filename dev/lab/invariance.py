#!/usr/bin/env python3
"""Measure phase/layout sensitivity (spread across phases 0, 16, 32, 48).

Uses bench --tune with 4 clean phase variants (all knobs at DEFAULT) so we can
see which functions have true structural alignment sensitivity vs call-site
aliasing (compare default vs --diverse vs --cold).

Examples:
    dev/lab/invariance.py --hosts local --mode diverse
    dev/lab/invariance.py --hosts local,lab1,lab2 --mode cold
"""
import argparse
import json
import statistics
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(ROOT / 'dev'))

from opt.library import PUBLIC, slot_target
from opt.profile import DEFAULT
sys.path.insert(0, str(HERE))
from run import tag_name
from tune import prepare_hosts, run_variants


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--tag', default='inv', type=tag_name)
    ap.add_argument('--clock', choices=('hold', 'free'), default='hold')
    ap.add_argument('--hosts', default='local')
    ap.add_argument('--slots', default=','.join(PUBLIC))
    ap.add_argument('--mode', choices=['plain', 'diverse', 'cold'], default='diverse')
    ap.add_argument('--runs', type=int, default=1)
    ap.add_argument('--jcc64', action='store_true', help='evaluate phases with jcc64=True')
    args = ap.parse_args()

    configs, hosts, slots = prepare_hosts(args, ap)
    variants = {}
    for h in hosts:
        cfg = configs[hosts[h]]
        for slot in slots:
            full = slot_target(cfg, slot)
            base_k = dict(DEFAULT)
            if args.jcc64 and not full.endswith('_jcc'):
                base_k['jcc64'] = True
            variants[full] = [{'name': 'p%d' % ph, **{**base_k, 'phase': ph}} for ph in (0, 16, 32, 48)]

    prof_path = ROOT / 'dev/profiles.json'
    profiles = json.loads(prof_path.read_text()) if prof_path.exists() else {}
    extra = [] if args.mode == 'plain' else ['--' + args.mode]
    runs = run_variants(args.tag, hosts, slots, variants, profiles, args, extra)
    for h in hosts:
        print(f'\n=== Phase invariance ({h}, mode={args.mode}, jcc64={args.jcc64}) ===')
        all_runs = runs[h]
        spreads = []
        bases = []
        for slot in slots:
            by_ph = {}
            for rd in all_runs:
                if slot not in rd:
                    continue
                for cand, ratio in rd[slot]['stage1'].items():
                    if '__v__p' in cand:
                        ph = int(cand.split('__v__p', 1)[1])
                        by_ph.setdefault(ph, []).append(ratio / 1e4)
            if not by_ph:
                continue
            meds = {ph: statistics.median(vs) for ph, vs in sorted(by_ph.items())}
            # If base itself is one of the 4 phases (deduped), include 0.0 for it
            chosen = None
            for ph in (0, 16, 32, 48):
                if ph not in meds:
                    meds[ph] = 0.0
                    chosen = ph
            vals = [meds[ph] for ph in (0, 16, 32, 48)]
            sp = max(vals) - min(vals)
            spreads.append(sp)
            # Re-center around mean of the 4 phases so numbers are layout-neutral!
            avg = statistics.mean(vals)
            base_vs_avg = -avg
            bases.append(base_vs_avg)
            rel = ' '.join(f'p{ph:02d}:{meds[ph]-avg:+5.2f}%' for ph in (0, 16, 32, 48))
            ch_s = f'p{chosen:02d}' if chosen is not None else '---'
            flag = '  <-- SENSITIVE' if sp >= 2.0 else ''
            print(f'  {slot:9s} spread={sp:5.2f}% auto={ch_s}({base_vs_avg:+5.2f}%) | {rel}{flag}')
        if spreads:
            print(f'  Summary: mean_spread={statistics.mean(spreads):.2f}%, max_spread={max(spreads):.2f}%, auto_vs_avg={statistics.mean(bases):+.2f}%, sensitive(>=2%)={sum(s>=2.0 for s in spreads)}/{len(spreads)}')


if __name__ == '__main__':
    main()
