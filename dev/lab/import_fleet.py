import argparse
import collections
import lzma
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import objective
import rules
from objective import norm_cand


def strip_jcc(name):
    return objective.strip_jcc(norm_cand(name))


def fields(line):
    return dict(p.split('=', 1) for p in line.split()[1:] if '=' in p)


def started(lines):
    for line in lines:
        if line.startswith('F key=started '):
            return int(fields(line)['value'])
    return 0


def rebase(group, keep):
    last = {(kv['leader'], kv['cand']): kv for kv in group}
    kept = [kv for kv in group if keep(kv['leader']) and keep(kv['cand'])]
    direct = {frozenset((kv['leader'], kv['cand'])) for kv in kept}
    via = collections.defaultdict(dict)
    for (leader, cand), kv in last.items():
        if keep(leader) != keep(cand):
            real, hub, sign = (cand, leader, 1) if keep(cand) else (leader, cand, -1)
            via[hub][real] = (sign * int(kv['ratio_ppm']), kv)
    for links in via.values():
        anchor = min(links, key=lambda c: links[c][0])
        base, akv = links[anchor]
        for real, (ratio, kv) in links.items():
            if real != anchor and frozenset((anchor, real)) not in direct:
                direct.add(frozenset((anchor, real)))
                kept.append(dict(kv, cand=real, leader=anchor, ratio_ppm=str(ratio - base),
                                 se_ppm=str(int(math.hypot(int(kv['se_ppm']), int(akv['se_ppm'])))),
                                 runs=str(min(int(kv['runs']), int(akv['runs']))), verdict='-'))
    return kept


def convert(lines, expected):
    out, groups, leaders = [], collections.defaultdict(list), collections.defaultdict(collections.Counter)
    for line in lines:
        kind = line.split(' ', 1)[0]
        if kind == 'K':
            continue
        if kind not in ('C', 'W', 'T'):
            out.append(line)
            continue
        kv = fields(line)
        if kind == 'T':
            groups[kv['slot']].append(kv)
            continue
        if kind == 'C':
            kv['cands'] = ','.join(c for c in kv['cands'].split(',') if strip_jcc(c) in expected.get(kv['slot'], ()))
            leaders[kv['slot']][kv['cands'].split(',')[0]] += 0
        out.append((kind, kv))
    for slot, group in groups.items():
        for kv in rebase(group, lambda c: strip_jcc(c) in expected.get(slot, ())):
            out.append('T ' + ' '.join('%s=%s' % x for x in kv.items()))
            leaders[slot][kv['leader']] += 1
    res = []
    for item in out:
        if isinstance(item, str):
            res.append(item)
            continue
        kind, kv = item
        ours = expected.get(kv['slot'], ())
        if kind == 'W':
            ties = [c for c in kv['ties'].split(';') if strip_jcc(c) in ours]
            if strip_jcc(kv['winner']) not in ours:
                kv['winner'] = ties[0] if ties else leaders[kv['slot']].most_common(1)[0][0]
            if strip_jcc(kv['best']) not in ours:
                kv['best'] = kv['winner']
            kv['ties'] = ';'.join(ties) or kv['winner']
        res.append(kind + ' ' + ' '.join('%s=%s' % x for x in kv.items()))
    return res


def facts_of(lines):
    return int(fields(next(l for l in lines if l.startswith('H ')))['facts'], 0)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('src', type=Path)
    ap.add_argument('out', type=Path)
    args = ap.parse_args()
    src = rules.Sources(Path(__file__).resolve().parents[2])
    by_machine = collections.defaultdict(list)
    for path in sorted(args.src.glob('*.txt.xz')):
        lines = lzma.decompress(path.read_bytes()).decode().splitlines()
        by_machine[path.name.split('.', 1)[0], facts_of(lines)].append(lines)
    variants = collections.Counter(slug for slug, _ in by_machine)
    args.out.mkdir(parents=True, exist_ok=True)
    for (slug, facts), runs in sorted(by_machine.items()):
        lines = max(runs, key=started)
        expected = src.expected_slots({name for name, val in src.bits.items() if facts & val})
        text = '\n'.join(convert(lines, expected)) + '\n'
        name = slug if variants[slug] == 1 else '%s-%x' % (slug, facts)
        (args.out / ('%s.txt.xz' % name)).write_bytes(lzma.compress(text.encode()))
    print('%d machines from %d files' % (len(by_machine), sum(map(len, by_machine.values()))))

if __name__ == '__main__':
    main()
