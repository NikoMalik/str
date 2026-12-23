#!/usr/bin/env python3
import argparse
import collections
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(ROOT / 'dev'))
sys.path.insert(0, str(HERE))

import objective  # noqa: E402
import rules  # noqa: E402


def regret(src, model, host, host_wls):
    _, cr = rules._eval_model_on_host(src, model, host, host_wls)
    costs = [r for fam in rules.FAMILIES for _, _, r in cr[fam]]
    return 100.0 * sum(costs) / max(1, len(costs))


def check_runs(src, dirs):
    runs = []
    for d in dirs:
        for path in sorted(Path(d).glob('*.txt*')):
            run = objective.Run(path)
            run.machine = run.name
            runs.append(run)
    return objective.machine_wls(runs, src.bits) if runs else ({}, {})


def main():
    ap = argparse.ArgumentParser(description='train the model with new fleet files and score every known host')
    ap.add_argument('new', nargs='+', help='imported fleet files to add to training')
    ap.add_argument('--check', action='append', default=[], help='directory of extra runs to score, any file names')
    ap.add_argument('--group-only', action='store_true', help='train only the rules of their vendor group')
    ap.add_argument('--tolerance', type=float, default=0.3, help='allowed regret increase per cpu in percentage points')
    args = ap.parse_args()

    src = rules.Sources(ROOT)
    fleet = objective.load_fleet(ROOT / 'dev/lab/fleet')
    new = [objective.Run(p) for p in args.new]
    added = sorted({r.machine for r in new})
    base_train = sorted({r.machine for r in fleet} - rules.HELD_OUT)
    if set(added) & set(base_train):
        raise SystemExit('already trained on: ' + ', '.join(sorted(set(added) & set(base_train))))
    held = {r.machine for r in fleet} & set(added)
    hosts, wls = objective.machine_wls(fleet + [r for r in new if r.machine not in held], src.bits)
    base = rules.fit_model(src, hosts, wls, base_train)
    group_only = rules.GROUP_ONLY | set(added) if args.group_only else rules.GROUP_ONLY
    cand = rules.fit_model(src, hosts, wls, base_train + added, group_only)

    check_hosts, check_wls = check_runs(src, args.check)
    scored = collections.defaultdict(lambda: [[], []])
    for pool, pool_wls in ((hosts, wls), (check_hosts, check_wls)):
        for m, host in pool.items():
            cpu = m.split('.')[0]
            for i, model in enumerate((base, cand)):
                scored[cpu][i].append(regret(src, model, host, pool_wls[m]))

    worse = []
    print('%-36s %5s %8s %8s %8s' % ('cpu', 'runs', 'before', 'after', 'delta'))
    for cpu, (before, after) in sorted(scored.items()):
        b, a = sum(before) / len(before), sum(after) / len(after)
        mark = ''
        if cpu not in added and a - b > args.tolerance:
            worse.append(cpu)
            mark = '  worse'
        print('%-36s %5d %7.2f%% %7.2f%% %+7.2f%s' % (cpu, len(before), b, a, a - b, mark))
    if worse:
        print('%s makes %s worse, try --group-only or keep it in HELD_OUT' % (', '.join(added), ', '.join(worse)))
        return 1
    print('%s can join the training set' % ', '.join(added))
    return 0


if __name__ == '__main__':
    sys.exit(main())
