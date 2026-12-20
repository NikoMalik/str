#!/usr/bin/env python3
"""Leave-One-Machine-Out (LOMO) predictive-power check for the fleet dispatch solver.

For every machine m in the fleet bag (size N) it trains dev/rules.py on the other N-1
machines and on all N machines, diffs the predicted table for m (N vs N-1) and reports
offline WLS regret (mean + worst slot).

Examples:
    dev/lab/lomo.py
    dev/lab/lomo.py --fleet dev/lab/fleet
"""
import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(ROOT / 'dev'))
sys.path.insert(0, str(HERE))

import rules  # noqa: E402
import run as runmod  # noqa: E402


def slug_to_host_map():
    return {cfg['slug']: name for name, cfg in runmod.HOSTS.items()}


def offline_lomo(fleet_dir):
    """Fit full (N) and every leave-one-out (N-1) model; return per-machine diagnostics."""
    src, hosts, wls, full_model, _, _ = rules.decide(ROOT, fleet_dir)
    all_machines = sorted(hosts.keys())
    if len(all_machines) < 2:
        raise SystemExit('need at least 2 machines in %s for LOMO validation' % fleet_dir)

    rows = []
    for slug in all_machines:
        train_m = [m for m in all_machines if m != slug]
        loo_model = rules.fit_model(src, hosts, wls, train_m)
        pred_full = rules.predict_host(src, full_model, hosts[slug])
        pred_loo = rules.predict_host(src, loo_model, hosts[slug])
        diffs = rules.diff_predictions(pred_full, pred_loo)

        sr_n, cr_n = rules._eval_model_on_host(src, full_model, hosts[slug], wls[slug])
        sr_l, cr_l = rules._eval_model_on_host(src, loo_model, hosts[slug], wls[slug])

        def summarize_regret(sr, cr):
            s_mean = 100.0 * sum(r for _, _, r in sr) / max(1, len(sr))
            all_c = [('%s.%d' % (f, k), p, r) for f in rules.FAMILIES for k, p, r in cr[f]]
            c_mean = 100.0 * sum(r for _, _, r in all_c) / max(1, len(all_c))
            all_items = [(s, p, r) for s, p, r in sr] + all_c
            worst = max(all_items, key=lambda x: x[2]) if all_items else ('-', '-', 0.0)
            return s_mean, c_mean, (worst[0], worst[1], 100.0 * worst[2])

        sn, cn, wn = summarize_regret(sr_n, cr_n)
        sl, cl, wl = summarize_regret(sr_l, cr_l)
        rows.append({
            'slug': slug,
            'host': slug_to_host_map().get(slug),
            'n_diffs': len(diffs),
            'diffs': diffs,
            'full_scalar_pct': round(sn, 2),
            'full_class_pct': round(cn, 2),
            'full_worst': {'slot': wn[0], 'pick': wn[1], 'regret_pct': round(wn[2], 2)},
            'loo_scalar_pct': round(sl, 2),
            'loo_class_pct': round(cl, 2),
            'loo_worst': {'slot': wl[0], 'pick': wl[1], 'regret_pct': round(wl[2], 2)},
        })
    return rows


def print_offline(rows):
    print('=== OFFLINE LOMO (N in-bag vs N-1 held-out across %d machines) ===' % len(rows))
    print('  %-28s | %5s | %11s | %11s | %s' % (
        'machine', 'diffs', 'N (s / c)', 'N-1 (s / c)', 'worst N-1 slot regret',
    ))
    print('  ' + '-' * 96)
    for r in rows:
        tag = '%s (%s)' % (r['host'], r['slug']) if r['host'] else r['slug']
        if len(tag) > 28:
            tag = r['slug'][:28]
        w = r['loo_worst']
        print('  %-28s | %5d | %4.2f / %4.2f | %4.2f / %4.2f | %s=%s (+%.2f%%)' % (
            tag, r['n_diffs'], r['full_scalar_pct'], r['full_class_pct'],
            r['loo_scalar_pct'], r['loo_class_pct'], w['slot'], w['pick'], w['regret_pct'],
        ))
        for d in r['diffs']:
            print('      diff: %s' % d)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--fleet', default='', help='fleet directory (default dev/lab/fleet)')
    args = ap.parse_args()
    print_offline(offline_lomo(Path(args.fleet).resolve() if args.fleet else HERE / 'fleet'))
    return 0


if __name__ == '__main__':
    sys.exit(main())
