#!/usr/bin/env python3
"""Checks of the friendship engine on decompiled files.

Usage:
  friend_checks.py order BAF
      Every block that holds RA#Friend or RA#FrTimer comes after every quest
      block (a block that names RA#PoF").
  friend_checks.py replies D DELAY CH7
      In the decompiled RA#RODJ.d: every state whose trigger names RA#Friend is
      an opening state; it carries !GlobalGT("CHAPTER","GLOBAL",CH7), has at
      least 2 replies, and every reply's action holds both
      IncrementGlobal("RA#Friend","GLOBAL",1) and
      RealSetGlobalTimer("RA#FrTimer","GLOBAL",DELAY). Prints the opening
      triggers' Friend values on success. Every GOTO target of an opening state
      must exist and no transition reachable from it may make him leave
      (LeaveParty, SetLeavePartyDialogFile).
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import baf_blocks  # noqa: E402

STATE = re.compile(r"IF\s+(?:WEIGHT\s+#-?\d+\s*)?~(?P<trig>[^~]*)~\s+THEN\s+BEGIN\s+(?P<label>\S+)", re.S)
TRANS = re.compile(
    r"IF\s+~(?P<cond>[^~]*)~\s+THEN\s+"
    r"(?:(?P<reply>REPLY)\s+(?:~[^~]*~|#\d+)\s*(?:\[[^\]]*\]\s*)?)?"
    r"(?:DO\s+~(?P<act>[^~]*)~\s*)?"
    r"(?:(?:UNSOLVED_|SOLVED_)?JOURNAL\s+(?:~[^~]*~|#\d+)\s*)?"
    r"(?:(?:GOTO\s+(?P<goto>\S+))|(?:EXTERN\s+~?(?P<ef>[^\s~]+)~?\s+(?P<el>\S+))|(?P<exit>EXIT))",
    re.S,
)
sq = lambda s: re.sub(r"\s+", "", s)


def order(path):
    b = baf_blocks.blocks(path)
    quest = [i for i, x in enumerate(b) if 'RA#PoF"' in x]
    fr = [i for i, x in enumerate(b) if "RA#Friend" in x or "RA#FrTimer" in x]
    if not quest or not fr:
        print("no quest blocks (%d) or friendship blocks (%d)" % (len(quest), len(fr)))
        return 1
    if min(fr) < max(quest):
        print("friendship block %d comes before quest block %d" % (min(fr) + 1, max(quest) + 1))
        return 1
    return 0


def replies(path, delay, ch7):
    text = re.sub(r"/\*.*?\*/", "", open(path, encoding="latin-1").read(), flags=re.S)
    starts = [(s.start(), s.group("label"), sq(s.group("trig"))) for s in STATE.finditer(text)]
    states, trans = {}, {}
    for i, (pos, label, trig) in enumerate(starts):
        end = starts[i + 1][0] if i + 1 < len(starts) else len(text)
        body = text[pos:end]
        states[label] = trig
        trans[label] = [(bool(m.group("reply")), sq(m.group("act") or ""), m.group("goto"))
                        for m in TRANS.finditer(body, STATE.match(body).end())]
    opening = [l for l, t in states.items() if "RA#Friend" in t]
    if not opening:
        print("no opening state names RA#Friend")
        return 1
    bad = 0
    inc, tim = 'IncrementGlobal("RA#Friend","GLOBAL",1)', 'RealSetGlobalTimer("RA#FrTimer","GLOBAL",%s)' % delay
    gate = '!GlobalGT("CHAPTER","GLOBAL",%s)' % ch7
    for l in opening:
        if gate not in states[l]:
            print("%s: no %s" % (l, gate)); bad = 1
        rs = [t for t in trans[l] if t[0]]
        if len(rs) < 2:
            print("%s: %d replies" % (l, len(rs))); bad = 1
        for _, act, _ in rs:
            if inc not in act or tim not in act:
                print("%s: a reply lacks the counter or the timer" % l); bad = 1
        # walk everything reachable
        seen, todo = set(), [l]
        while todo:
            n = todo.pop()
            if n in seen:
                continue
            seen.add(n)
            if n not in trans:
                print("%s: leads to unknown state %s" % (l, n)); bad = 1
                continue
            for _, act, goto in trans[n]:
                if "LeaveParty" in act or "LeavePartyDialog" in act:
                    print("%s: a path makes him leave" % l); bad = 1
                if goto:
                    todo.append(goto)
    for l in opening:
        print(re.sub(r".*RA#Friend\",\"GLOBAL\",(\d+)\).*", r"\1", states[l]))
    return bad


if __name__ == "__main__":
    a = sys.argv
    if a[1] == "order":
        sys.exit(order(a[2]))
    if a[1] == "replies":
        sys.exit(replies(a[2], a[3], a[4]))
    sys.exit(2)
