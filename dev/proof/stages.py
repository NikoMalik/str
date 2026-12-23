#!/usr/bin/env python3
import argparse
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def stages(graph, count, shards):
    names = {e['node']: e['name'] for e in graph['exports']}
    nodes = {n['id']: n for n in graph['nodes']}
    proofs = {i for i, n in nodes.items() if 'node.py' in json.dumps(n.get('cmd')) or n.get('descr') == 'CP'}
    level = {}

    def depth(i):
        if i not in level:
            level[i] = 1 + max((depth(d) for d in nodes[i]['deps'] if d in proofs), default=-1)
        return level[i]

    out = [[] for _ in range(count)]
    for i in sorted(proofs, key=lambda i: names[i]):
        out[min(depth(i), count - 1)].append(names[i])
    return [[' '.join(stage[k::shards]) for k in range(min(shards, len(stage)))] for stage in out]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--stages', type=int, default=7)
    ap.add_argument('--shards', type=int, default=16)
    args = ap.parse_args()
    graph = subprocess.run([str(ROOT / 'build'), '-G', 'proof'], cwd=ROOT, check=True,
                           capture_output=True, text=True).stdout.splitlines()[0]
    for k, stage in enumerate(stages(json.loads(graph), args.stages, args.shards)):
        print(f's{k}={json.dumps(stage)}')


if __name__ == '__main__':
    main()
