"""Walks decompiled dialogue (.D) files and checks the recruitment outcomes.

Usage: dlg_outcomes.py RECRUIT_NUMBERS FILE.D [FILE.D ...]

For every outcome number N in RECRUIT_NUMBERS (comma separated) the scene must
set RA#Recruit to N (a DO action in some transition), or the outcome must at
least have a state whose trigger names RA#Recruit N. From those start points a
walk along GOTO and EXTERN transitions (across all files) has to reach a
transition whose action holds JoinParty(). Prints one "outcome N: ..." line per
failure and exits 1 when anything fails.
"""
import re
import sys
from collections import defaultdict

STATE = re.compile(r"IF\s+~(?P<trig>[^~]*)~\s+THEN\s+BEGIN\s+(?P<label>\S+)", re.S)
TRANS = re.compile(
    r"IF\s+~(?P<cond>[^~]*)~\s+THEN\s+"
    r"(?:REPLY\s+(?:~[^~]*~|#\d+)\s*(?:\[[^\]]*\]\s*)?)?"
    r"(?:DO\s+~(?P<act>[^~]*)~\s*)?"
    r"(?:JOURNAL\s+(?:~[^~]*~|#\d+)\s*)?"
    r"(?:(?:GOTO\s+(?P<goto>\S+))|(?:EXTERN\s+~?(?P<ef>[^\s~]+)~?\s+(?P<el>\S+))|(?P<exit>EXIT))",
    re.S,
)


def load(paths):
    states = {}    # (file, label) -> trigger
    edges = defaultdict(list)  # node -> [(action, target or None)]
    for path in paths:
        text = open(path, encoding="latin-1").read()
        text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)  # the decompiler's text comments
        m = re.search(r"BEGIN\s+~([^~]+)~", text)
        fname = m.group(1).upper() if m else path
        starts = [(s.start(), s.group("label"), s.group("trig")) for s in STATE.finditer(text)]
        for i, (pos, label, trig) in enumerate(starts):
            end = starts[i + 1][0] if i + 1 < len(starts) else len(text)
            body = text[pos:end]
            node = (fname, label)
            states[node] = trig
            # skip the state's own header when scanning transitions
            header = STATE.match(body)
            for t in TRANS.finditer(body, header.end()):
                if t.group("goto"):
                    tgt = (fname, t.group("goto"))
                elif t.group("ef"):
                    tgt = (t.group("ef").upper(), t.group("el"))
                else:
                    tgt = None
                edges[node].append((t.group("act") or "", tgt))
    return states, edges


def main():
    wanted = [int(x) for x in sys.argv[1].split(",")]
    states, edges = load(sys.argv[2:])
    bad = 0
    for n in wanted:
        setter = re.compile(r'SetGlobal\("RA#Recruit","GLOBAL",%d\)' % n)
        trig = re.compile(r'Global\("RA#Recruit","GLOBAL",%d\)' % n)
        starts, found = [], False
        for node, outs in edges.items():
            for act, tgt in outs:
                if setter.search(act):
                    found = True
                    starts.append(tgt if tgt else node)
        for node, t in states.items():
            if trig.search(t):
                found = True
                starts.append(node)
        if not found:
            print("outcome %d: nothing sets or tests RA#Recruit %d" % (n, n))
            bad = 1
            continue
        seen, todo, joined = set(), [s for s in starts if s], False
        for s in starts:
            if any("JoinParty()" in a for a, _ in edges.get(s, [])):
                joined = True
        while todo and not joined:
            node = todo.pop()
            if node in seen:
                continue
            seen.add(node)
            for act, tgt in edges.get(node, []):
                if "JoinParty()" in act:
                    joined = True
                if tgt and tgt not in seen:
                    todo.append(tgt)
        if not joined:
            print("outcome %d: no path reaches a JoinParty() reply" % n)
            bad = 1
    sys.exit(bad)


main()
