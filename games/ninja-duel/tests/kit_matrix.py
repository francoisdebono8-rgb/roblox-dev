#!/usr/bin/env python3
"""The kits against one another, the computer on both sides, on every core (tests/KitMatrix.sim.luau, mode "pairs").

    python3 tests/kit_matrix.py [strength ...] [--seeds N]      e.g. 0.5 1.5 --seeds 4
Prints, for each strength, the share of its rounds each kit wins and how long they last; then the mean of the strengths."""
import argparse
import collections
import os
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__)); LUNE = os.environ.get("LUNE", os.path.expanduser("~/.ninja-duel-tools/lune"))
a = argparse.ArgumentParser(); a.add_argument("strength", nargs="*", type=float, default=[0.5, 1.5]); a.add_argument("--seeds", type=int, default=4); a = a.parse_args()
cores = os.cpu_count() or 1; parts = 14; mean = collections.defaultdict(list)
for x in a.strength:
    todo = list(range(parts)); live = []; lines = []
    while todo or live:
        while todo and len(live) < cores:
            live.append(subprocess.Popen([LUNE, "run", "tests/KitMatrix.sim.luau", "pairs", str(x), str(a.seeds), str(todo.pop(0)), str(parts)], cwd=os.path.dirname(HERE), stdout=subprocess.PIPE, text=True))
        p = live.pop(0); lines += p.communicate()[0].split("\n"); assert p.returncode == 0
    won, n, time = collections.Counter(), collections.Counter(), collections.Counter()
    for l in filter(None, lines):
        ka, kb, w, k, t = l.split(); w, k, t = int(w), int(k), float(t)
        won[ka] += w; won[kb] += k - w
        for q in (ka, kb):
            n[q] += k; time[q] += t
    print("strength %s: " % x + "  ".join("%s %d%% (%d s)" % (k, 100 * won[k] / n[k], time[k] / n[k]) for k in sorted(n, key=lambda k: -won[k] / n[k])), flush=True)
    for k in n:
        mean[k].append(100 * won[k] / n[k])
print("mean: " + "  ".join("%s %d" % (k, sum(v) / len(v)) for k, v in sorted(mean.items(), key=lambda i: -sum(i[1]) / len(i[1]))))
