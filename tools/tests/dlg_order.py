#!/usr/bin/env python3
"""Check the order in which the engine tests the start states of a dialogue.

Usage: dlg_order.py FILE.D FIRST_REGEX LATER_REGEX [LATER_REGEX ...]

FILE.D is a decompiled dialogue. Only states with a trigger can start a talk; the
engine tests them in WEIGHT order, and the decompiler prints "WEIGHT #n" on a
state when that order is not the file order (a state made with CHAIN IF WEIGHT,
say). Without any WEIGHT in the file the order is the file's. The regexes are
matched against the triggers with all whitespace removed. Exactly one state must
match FIRST_REGEX, at least one must match each LATER_REGEX, and the first must
be tested before every later one. Prints one line per failure and exits 1.
"""
import re
import sys

STATE = re.compile(
    r"IF\s+(?:WEIGHT\s+#(?P<w>-?\d+)\s*(?:/\*.*?\*/)?\s*)?~(?P<trig>[^~]*)~\s+THEN\s+BEGIN\s+(?P<label>\S+)",
    re.S,
)


def main(a):
    if len(a) < 4:
        print(__doc__, file=sys.stderr)
        return 2
    text = open(a[1], encoding="latin-1").read()
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    states = []
    for i, m in enumerate(STATE.finditer(text)):
        trig = re.sub(r"\s+", "", m.group("trig"))
        if not trig:
            continue  # no trigger: never starts a talk
        w = int(m.group("w")) if m.group("w") is not None else None
        states.append((w, i, trig, m.group("label")))
    weighted = any(s[0] is not None for s in states)
    # Without WEIGHT the file order is the order; with it, a state without one is not weighed.
    key = (lambda s: (s[0] if s[0] is not None else 10 ** 9, s[1])) if weighted else (lambda s: s[1])
    order = {s[3]: n for n, s in enumerate(sorted(states, key=key))}
    first = [s for s in states if re.search(a[2], s[2])]
    if len(first) != 1:
        print("%d states match %s, expected one" % (len(first), a[2]))
        return 1
    bad = 0
    for rx in a[3:]:
        later = [s for s in states if re.search(rx, s[2]) and s is not first[0]]
        if not later:
            print("no state matches %s" % rx)
            bad = 1
        for s in later:
            if order[s[3]] < order[first[0][3]]:
                print("a state matching %s is tested before the one matching %s" % (rx, a[2]))
                bad = 1
    return bad


if __name__ == "__main__":
    sys.exit(main(sys.argv))
