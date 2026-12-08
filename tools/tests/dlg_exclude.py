#!/usr/bin/env python3
"""Check that no path of a dialogue sets one value after another.

Usage: dlg_exclude.py SETTER FORBIDDEN FILE.D [FILE.D ...]

Walks the decompiled dialogue (.D) files together, along GOTO and EXTERN
transitions across all of them, as dlg_flow.py does. At least one transition
must have an action that holds the fixed string SETTER (whitespace ignored). From
every such transition, the transition itself and every transition after it (on any
path) must not hold the fixed string FORBIDDEN. Prints one line per failure and
exits 1. Used to show that a branch which sets one outcome never sets another.
"""
import os
import sys

# python3 -I leaves the script's folder off sys.path; dlg_flow.py is its neighbour.
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dlg_flow import load, squash  # noqa: E402


def closure(edges, start):
    seen, todo, acts = set(), list(start), []
    while todo:
        node = todo.pop()
        if node in seen:
            continue
        seen.add(node)
        for act, tgt in edges.get(node, []):
            acts.append(act)
            if tgt and tgt not in seen:
                todo.append(tgt)
    return acts


def main(a):
    if len(a) < 4:
        print(__doc__, file=sys.stderr)
        return 2
    setter, forbidden = squash(a[1]), squash(a[2])
    edges, _ = load(a[3:])
    found = [(act, tgt) for outs in edges.values() for act, tgt in outs if setter in act]
    if not found:
        print("no transition holds %s" % a[1])
        return 1
    bad = 0
    for act, tgt in found:
        after = [act] + closure(edges, [tgt] if tgt else [])
        if any(forbidden in x for x in after):
            print("a path that sets %s goes on to set %s" % (a[1], a[2]))
            bad = 1
    return bad


if __name__ == "__main__":
    sys.exit(main(sys.argv))
