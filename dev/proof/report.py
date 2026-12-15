#!/usr/bin/env python3
"""List the smoke and extended machine-code proofs materialized by ./build."""
import argparse
import json
from pathlib import Path

if __package__:
    from . import targets
else:
    import targets

HERE = Path(__file__).resolve().parent


def results(path):
    if not path.is_file():
        return []
    return [json.loads(line[7:]) for line in path.read_text().splitlines() if line.startswith('RESULT ')]


def extended():
    for spec, funcs in targets.FUNCS.items():
        for config, func in funcs.items():
            yield targets.name(spec, config), func, spec, targets.SPLIT.get((spec, config), 1)
    for spec, func in targets.DERIVED.items():
        yield spec, func, spec, targets.DERIVED_CASES.get(spec, 1)


def report(title, out, cases, summary):
    done, missing = [], []
    for name, func, spec, classes in cases:
        rows = results(out / (name + '.txt'))
        ok = rows and all((r['func'], r['spec'], r['result']) == (func, spec, 'proved') for r in rows)
        if classes is not None:
            ok = ok and len(rows) == 1 and rows[0].get('classes') == classes and rows[0].get('max') == 'induct'
        if ok:
            paths = sum(r['paths'] for r in rows)
            seconds = sum(r['seconds'] for r in rows)
            done.append(f'{name:26} {func:35} {paths:6} paths {seconds:9.1f} s')
        else:
            missing.append(f'{name:26} {func}')
    print(f'{title} proved {len(done)} of {len(done) + len(missing)}')
    if not summary:
        for line in done:
            print('  ' + line)
        if missing:
            print(f'Missing or out of date ({len(missing)})')
            for line in missing:
                print('  ' + line)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--build', type=Path, default=HERE.parent.parent / '.build')
    ap.add_argument('--summary', action='store_true')
    args = ap.parse_args()
    out = args.build / 'proof'
    smoke = ((name, func, spec, None) for name, func, spec, _ in targets.SMOKE)
    report('Smoke', out / 'asm', smoke, args.summary)
    report('Extended', out, extended(), args.summary)


if __name__ == '__main__':
    main()
