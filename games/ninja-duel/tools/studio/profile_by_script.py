#!/usr/bin/env python3
"""What each script costs, from the raw file of a Script Profiler capture.

    python3 tools/studio/profile_by_script.py CAPTURE.json [functions]

CAPTURE.json: robloxstudio-mcp capture_script_profiler with output_path (client-1 or server). The profiler gives totals with
everything a function calls; this gives each script its own time (a native call counts for the script that makes it), as a
share of the capture. (26/12: it showed the filming tool, closed, taking 28 % of the client in a duel.)
"""
import collections
import json
import sys


def main():
    data = json.load(open(sys.argv[1], encoding='utf-8'))
    most = int(sys.argv[2]) if len(sys.argv) > 2 else 24
    nodes, functions = data['Nodes'], data['Functions']
    span = max((data['SessionEndTime'] - data['SessionStartTime']) / 1000, .001)

    def length(n):
        return nodes[n - 1].get('TotalDuration', 0)

    scripts, calls = collections.Counter(), collections.Counter()

    def walk(n, script, function):
        node = nodes[n - 1]
        below = node.get('NodeIds', [])
        own = length(n) - sum(length(c) for c in below)
        scripts[script] += own
        calls[script, function] += own
        for f, c in zip(node.get('FunctionIds', []), below):
            info = functions[f - 1]
            source = info.get('Source') or '?'
            if source in ('[C]', '?'):
                walk(c, script, function)
            else:
                walk(c, source.split('.')[-1], f"{info.get('Name') or '?'}:{info.get('Line')}")

    for category in data['Categories']:
        walk(category['NodeId'], category['Name'], '')
    share = 1e4 * span
    print(f'{span:.1f} s, scripts {sum(scripts.values()) / share:.0f} % of it')
    for name, own in scripts.most_common(most):
        print(f'  {own / share:5.1f} %  {name}')
    print('by function')
    for (name, function), own in calls.most_common(most):
        print(f'  {own / share:5.1f} %  {name} {function}')


if __name__ == '__main__':
    main()
