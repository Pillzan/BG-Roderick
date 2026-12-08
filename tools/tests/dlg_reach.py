#!/usr/bin/env python3
"""Check paths through one decompiled dialogue (.D) file.

Usage: dlg_reach.py FILE.D START_REGEX NEEDLE [START_REGEX NEEDLE ...]
       dlg_reach.py FILE.D --count START_REGEX NEEDLE

For every START_REGEX / NEEDLE pair: some state of FILE.D has a trigger matching
START_REGEX (whitespace in triggers is removed first, so write the regex
without it), and from that state a walk along GOTO transitions reaches a
transition whose action holds the fixed string NEEDLE (also whitespace-free).
Prints one line per failing pair and exits 1; with --count prints how many
states match START_REGEX and exits 0.
"""
import re
import sys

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


def load(path):
    text = open(path, encoding="latin-1").read()
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    starts = [(s.start(), s.group("label"), s.group("trig")) for s in STATE.finditer(text)]
    trig, edges = {}, {}
    for i, (pos, label, t) in enumerate(starts):
        end = starts[i + 1][0] if i + 1 < len(starts) else len(text)
        body = text[pos:end]
        trig[label] = squash(t)
        edges[label] = []
        header = STATE.match(body)
        for m in TRANS.finditer(body, header.end()):
            edges[label].append((squash(m.group("act") or ""), m.group("goto")))
    return trig, edges


def reaches(edges, start, needle):
    seen, todo = set(), [start]
    while todo:
        node = todo.pop()
        if node in seen:
            continue
        seen.add(node)
        for act, goto in edges.get(node, []):
            if needle in act:
                return True
            if goto:
                todo.append(goto)
    return False


def main(a):
    if len(a) < 4:
        print(__doc__, file=sys.stderr)
        return 2
    trig, edges = load(a[1])
    if a[2] == "--count":
        rx = re.compile(a[3])
        print(sum(1 for t in trig.values() if rx.search(t)))
        return 0
    rest, bad = a[2:], 0
    for i in range(0, len(rest) - 1, 2):
        rx, needle = re.compile(rest[i]), squash(rest[i + 1])
        starts = [l for l, t in trig.items() if rx.search(t)]
        if not starts:
            print("no state matches %s" % rest[i])
            bad = 1
        elif not all(reaches(edges, s, needle) for s in starts):
            print("a state matching %s does not reach %s" % (rest[i], rest[i + 1]))
            bad = 1
    return bad


if __name__ == "__main__":
    sys.exit(main(sys.argv))
