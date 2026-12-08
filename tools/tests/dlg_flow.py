#!/usr/bin/env python3
"""Check that every transition that sets a value leads on to another action.

Usage: dlg_flow.py COUNT SETTER TARGET FILE.D [FILE.D ...]
       dlg_flow.py --from TRIGGER_REGEX TARGET FILE.D [FILE.D ...]

Walks the decompiled dialogue (.D) files together, along GOTO and EXTERN
transitions across all of them (a CHAIN with interjections decompiles into
states of several files). Exactly COUNT transitions must have an action that
holds the fixed string SETTER (whitespace ignored). From each of them, the walk
must reach a transition whose action holds TARGET: the transition itself, or one
after it. With --from, the walk starts at every state whose trigger (whitespace
removed) matches TRIGGER_REGEX, at least one state must match, and each must
reach TARGET. Prints one line per failure and exits 1.
"""
import re
import sys
from collections import defaultdict

STATE = re.compile(r"IF\s+(?:WEIGHT\s+#-?\d+\s*)?~(?P<trig>[^~]*)~\s+THEN\s+BEGIN\s+(?P<label>\S+)", re.S)
TRANS = re.compile(
    r"IF\s+~(?P<cond>[^~]*)~\s+THEN\s+"
    r"(?:REPLY\s+(?:~[^~]*~|#\d+)\s*(?:\[[^\]]*\]\s*)?)?"
    r"(?:DO\s+~(?P<act>[^~]*)~\s*)?"
    r"(?:(?:UNSOLVED_|SOLVED_)?JOURNAL\s+(?:~[^~]*~|#\d+)\s*)?"
    r"(?:(?:GOTO\s+(?P<goto>\S+))|(?:EXTERN\s+~?(?P<ef>[^\s~]+)~?\s+(?P<el>\S+))|(?P<exit>EXIT))",
    re.S,
)


def squash(text):
    return re.sub(r"\s+", "", text)


def load(paths):
    edges = defaultdict(list)  # node -> [(action, target or None)]
    trigs = {}                 # node -> trigger, whitespace removed
    for path in paths:
        text = open(path, encoding="latin-1").read()
        text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
        fname = re.search(r"BEGIN\s+~([^~]+)~", text).group(1).upper()
        starts = [(s.start(), s.group("label")) for s in STATE.finditer(text)]
        for i, (pos, label) in enumerate(starts):
            end = starts[i + 1][0] if i + 1 < len(starts) else len(text)
            body = text[pos:end]
            header = STATE.match(body)
            trigs[(fname, label)] = squash(header.group("trig"))
            for t in TRANS.finditer(body, header.end()):
                if t.group("goto"):
                    tgt = (fname, t.group("goto"))
                elif t.group("ef"):
                    tgt = (t.group("ef").upper(), t.group("el"))
                else:
                    tgt = None
                edges[(fname, label)].append((squash(t.group("act") or ""), tgt))
    return edges, trigs


def reaches(edges, starts, target):
    seen, todo = set(), list(starts)
    while todo:
        node = todo.pop()
        if node in seen:
            continue
        seen.add(node)
        for act, tgt in edges.get(node, []):
            if target in act:
                return True
            if tgt and tgt not in seen:
                todo.append(tgt)
    return False


def main(a):
    if len(a) < 5:
        print(__doc__, file=sys.stderr)
        return 2
    if a[1] == "--from":
        rx, target = re.compile(a[2]), squash(a[3])
        edges, trigs = load(a[4:])
        starts = [n for n, t in trigs.items() if rx.search(t)]
        if not starts:
            print("no state matches %s" % a[2])
            return 1
        bad = 0
        for n in starts:
            if not reaches(edges, [n], target):
                print("a state matching %s does not reach %s" % (a[2], a[3]))
                bad = 1
        return bad
    count, setter, target = int(a[1]), squash(a[2]), squash(a[3])
    edges, _ = load(a[4:])
    found = [(act, tgt) for outs in edges.values() for act, tgt in outs if setter in act]
    bad = 0
    if len(found) != count:
        print("%d transitions hold %s, expected %d" % (len(found), a[2], count))
        bad = 1
    for act, tgt in found:
        ok = target in act or reaches(edges, [tgt] if tgt else [], target)
        if not ok:
            print("a transition with %s does not reach %s" % (a[2], a[3]))
            bad = 1
    return bad


if __name__ == "__main__":
    sys.exit(main(sys.argv))
