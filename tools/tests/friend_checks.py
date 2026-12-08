#!/usr/bin/env python3
"""Checks of the friendship engine on decompiled files.

Usage:
  friend_checks.py order BAF
      Every block that holds RA#Friend or RA#FrTimer comes after every quest
      block (a block that names RA#PoF" and not RA#Friend).
  friend_checks.py replies D DELAY CH7
      In the decompiled RA#RODJ.d: every state whose trigger names RA#Friend is
      an opening state; it carries !GlobalGT("CHAPTER","GLOBAL",CH7), has at
      least 2 replies, and every reply's action holds both
      IncrementGlobal("RA#Friend","GLOBAL",1) and
      RealSetGlobalTimer("RA#FrTimer","GLOBAL",DELAY). Prints the opening
      triggers' Friend values on success. Every GOTO target of an opening state
      must exist and no transition reachable from it may make him leave
      (LeaveParty, SetLeavePartyDialogFile).
  friend_checks.py variants D VALUE CH7 [LABEL_REGEX]
      In the decompiled RA#RODJ.d: the opening states on RA#Friend VALUE have
      mutually exclusive triggers. 30000 random worlds (party members in or out,
      valid for dialogue or not, globals 0-5, chapter below CH7) must make at
      most one of them true, exactly one when the last (fallback) state is
      counted, and every state must be true in at least one. Prints the number
      of states.
  friend_checks.py variants-src FILE.d FILE.tpa CH7 present|missing VALUE
      The same on the source friendship.d with the %ra_fr_*% variables of the
      tpa, in the world where Elara's and Isolde's banter files exist (the last
      OUTER_SPRINT of each variable) or do not (the first one). In the missing
      world the Elara and Isolde states must be False() and no other state
      may name an ED#, IS#, RA#BElara or RA#BIsolde global; in the present world
      other states may name them only negated.
  friend_checks.py mock D CH7 [VALUE [support]]
      Talk 4 (RA#Friend 7, the default VALUE): exactly one reply sets RA#FrMocked 1,
      only with Global("RA#FrSupport","GLOBAL",0); it has a twin reply with the same
      text under !Global("RA#FrSupport","GLOBAL",0) that sets nothing; no other
      transition of the talk sets RA#FrMocked or RA#FrSupport. With "support"
      (talk 7, VALUE 13) exactly one other reply sets RA#FrSupport 1 and no reply
      sets both flags.
  friend_checks.py setters D VALUE NEEDLE...
      Exactly one opening state on RA#Friend VALUE. Each NEEDLE (an action
      string) is held by exactly one of its replies, that reply also raises the
      counter, no reply holds two NEEDLEs, no other reply of the state and no
      follow-up state sets any RA#Fr flag.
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
    # A friendship raise or skip block may read RA#PoF; it is not a quest block.
    quest = [i for i, x in enumerate(b) if 'RA#PoF"' in x and "RA#Friend" not in x]
    # The quest blocks that unlock talks 7 and 8 also restart RA#FrTimer; they stay quest blocks.
    fr = [i for i, x in enumerate(b) if i not in quest and ("RA#Friend" in x or "RA#FrTimer" in x)]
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


ATOM = re.compile(r'(!?)(\w+)\(((?:"[^"]*"|[^()"])*)\)')


def atoms(trig):
    out = []
    for m in ATOM.finditer(trig):
        args = [x.strip().strip('"').lower() for x in re.findall(r'"[^"]*"|[^,]+', m.group(3))]
        out.append((m.group(1) == "!", m.group(2), args))
    return out


def evaluate(toks, world):
    """toks of one trigger; world: atom key -> value. All conditions are ANDed, OR(n) takes the next n."""
    i, res = 0, True
    while i < len(toks):
        neg, fn, args = toks[i]
        if fn == "OR":
            n = int(args[0])
            val = any(atom_value(t, world) for t in toks[i + 1:i + 1 + n])
            i += 1 + n
        else:
            val = atom_value(toks[i], world)
            i += 1
        res = res and val
    return res


def atom_value(tok, world):
    neg, fn, args = tok
    if fn == "True":
        v = True
    elif fn == "False":
        v = False
    elif fn in ("Global", "GlobalGT", "GlobalLT"):
        x = world[args[0]]
        v = x == int(args[2]) if fn == "Global" else x > int(args[2]) if fn == "GlobalGT" else x < int(args[2])
    elif fn in ("InParty", "IsValidForPartyDialogue"):
        v = world[(fn, args[0])]
    else:
        raise ValueError("unknown trigger %s" % fn)
    return v != neg


# Quest outcome flags are set to 1 only, never to another value.
BOOL = {"ra#pofunforgiven", "ra#pofjustice", "ra#pofvengeance", "ra#poftomaslost", "ra#frsupport", "ra#frmocked"}


def variant_problems(opening, value, ch7, samples=30000):
    """opening: list of (label, squashed trigger)."""
    import random
    rnd = random.Random(20261208)
    toks = {l: atoms(t) for l, t in opening}
    keys, gl = set(), set()
    for ts in toks.values():
        for neg, fn, args in ts:
            if fn in ("InParty", "IsValidForPartyDialogue"):
                keys.add((fn, args[0]))
            elif fn in ("Global", "GlobalGT", "GlobalLT"):
                gl.add(args[0])
    bad, seen = [], {l: 0 for l in toks}
    for _ in range(samples):
        p = rnd.choice((0.2, 0.5, 0.8))
        world = {k: rnd.random() < p for k in keys}
        for g in gl:
            world[g] = rnd.randint(0, 1) if g in BOOL else rnd.randint(0, 5)
        world["chapter"] = rnd.randint(1, ch7)
        world["ra#friend"] = value
        true = [l for l, ts in toks.items() if evaluate(ts, world)]
        if len(true) > 1 and len(bad) < 3:
            bad.append("two states true at once: %s" % ", ".join(true))
        if len(true) == 0 and len(bad) < 3:
            bad.append("no state true for a world with Friend %d" % value)
        for l in true:
            seen[l] += 1
    for l, n in seen.items():
        if n == 0 and "False()" not in dict(opening)[l]:
            bad.append("%s is never true" % l)
    return bad


def opening_states(text, value):
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    return [(s.group("label"), sq(s.group("trig"))) for s in STATE.finditer(text)
            if 'Global("RA#Friend","GLOBAL",%d)' % value in sq(s.group("trig"))]


def variants(path, value, ch7):
    op = opening_states(open(path, encoding="latin-1").read(), value)
    if not op:
        print("no opening state on RA#Friend %d" % value)
        return 1
    bad = variant_problems(op, int(value), int(ch7))
    for b in bad:
        print(b)
    print(len(op))
    return 1 if bad else 0


def expand_src(path, tpa, ch7, world):
    vals = {}
    for line in open(tpa, encoding="latin-1"):
        m = re.match(r"\s*OUTER_SPRINT\s+(ra_fr_\w+)\s+~(.*)~\s*(//.*)?$", line)
        if m:
            vals.setdefault(m.group(1), []).append(m.group(2))
    base = {"ra_elara_dv": "ED#E2", "ra_isolde_dv": "IS#I2", "ra_ch_7": str(ch7), "ra_friend_next": "FNEXT"}
    for k, v in vals.items():
        base[k] = v[0] if world == "missing" else v[-1]
    for _ in range(3):  # variables hold other variables
        base = {k: re.sub(r"%(\w+)%", lambda m: base.get(m.group(1), m.group(0)), v) for k, v in base.items()}
    text = "\n".join(re.sub(r"//.*", "", l) for l in open(path, encoding="latin-1"))
    return re.sub(r"%(\w+)%", lambda m: base.get(m.group(1), m.group(0)), text)


def variants_src(path, tpa, ch7, world, value):
    text = expand_src(path, tpa, ch7, world)
    left = sorted(set(re.findall(r"%\w+%", text)))
    if left:
        print("unresolved variables: %s" % " ".join(left))
        return 1
    op = opening_states(text, int(value))
    if not op:
        print("no opening state on RA#Friend %s" % value)
        return 1
    bad = variant_problems(op, int(value), int(ch7))
    own = lambda l: re.match(r"ra_f\d+_(elara|isolde)", l)
    foreign = re.compile(r"ED#|IS#|RA#BElara|RA#BIsolde", re.I)
    for l, t in op:
        mine = bool(own(l))
        if world == "missing":
            if mine and "False()" not in t:
                bad.append("%s is not False() without the banter file" % l)
            if not mine and foreign.search(t):
                bad.append("%s names an ED#/IS# or banter global with the mod missing" % l)
        elif not mine:
            for neg, fn, args in atoms(t):
                if any(foreign.search(x) for x in args) and not neg:
                    bad.append("%s names %s(%s) not negated" % (l, fn, ",".join(args)))
    for b in bad:
        print(b)
    print(len(op))
    return 1 if bad else 0


REPLY = re.compile(
    r"IF\s+~(?P<cond>[^~]*)~\s+THEN\s+REPLY\s+(?P<rt>~[^~]*~|#\d+)\s*(?:\[[^\]]*\]\s*)?"
    r"(?:DO\s+~(?P<act>[^~]*)~\s*)?"
    r"(?:(?:UNSOLVED_|SOLVED_)?JOURNAL\s+(?:~[^~]*~|#\d+)\s*)?"
    r"(?:GOTO\s+(?P<goto>\S+)|EXTERN\s+\S+\s+\S+|EXIT)",
    re.S,
)


def mock(path, ch7, value=7, support=False, want=1):
    text = re.sub(r"/\*.*?\*/", "", open(path, encoding="latin-1").read(), flags=re.S)
    starts = [(s.start(), s.group("label"), sq(s.group("trig"))) for s in STATE.finditer(text)]
    op = [i for i, (_, _, t) in enumerate(starts) if 'Global("RA#Friend","GLOBAL",%d)' % value in t]
    if len(op) != want:
        print("%d opening states on RA#Friend %d (want %d)" % (len(op), value, want))
        return 1
    def one(oi):
        pos, label, _ = starts[oi]
        end = starts[oi + 1][0] if oi + 1 < len(starts) else len(text)
        body = text[pos:end]
        rs = [(sq(m.group("cond")), m.group("rt"), sq(m.group("act") or "")) for m in REPLY.finditer(body)]
        bad = 0
        setting = [r for r in rs if 'SetGlobal("RA#FrMocked","GLOBAL",1)' in r[2]]
        if len(setting) != 1:
            print("%d replies set RA#FrMocked 1 (want 1)" % len(setting)); return 1
        cond, rt, _ = setting[0]
        if 'Global("RA#FrSupport","GLOBAL",0)' not in cond or '!Global("RA#FrSupport","GLOBAL",0)' in cond:
            print("the mocking reply is not under Global(RA#FrSupport,0): %s" % cond); bad = 1
        twins = [r for r in rs if r[1] == rt and r is not setting[0]]
        if len(twins) != 1:
            print("the mocking reply has %d twins (want 1)" % len(twins)); return 1
        if '!Global("RA#FrSupport","GLOBAL",0)' not in twins[0][0] or "RA#FrMocked" in twins[0][2] or "RA#FrSupport" in twins[0][2]:
            print("the twin reply is not exclusive or sets a flag: %s / %s" % twins[0][0:3:2]); bad = 1
        sup = [r for r in rs if 'SetGlobal("RA#FrSupport","GLOBAL",1)' in r[2]]
        if support:
            if len(sup) != 1:
                print("%d replies set RA#FrSupport 1 (want 1)" % len(sup)); return 1
            if sup[0] is setting[0] or "RA#FrMocked" in sup[0][2] or "RA#FrSupport\",\"GLOBAL\",0" in sup[0][0]:
                print("the support reply is the mocking reply, sets RA#FrMocked or is under a RA#FrSupport 0 test"); bad = 1
        for _, _, act in rs:
            if not support and ("RA#FrSupport\",\"GLOBAL\",1" in act or "RA#FrSupport\",\"GLOBAL\",2" in act):
                print("the talk sets RA#FrSupport"); bad = 1
            if 'IncrementGlobal("RA#Friend","GLOBAL",1)' not in act:
                print("a reply of the talk lacks the counter"); bad = 1
        # nothing after the opening state sets the flags
        lbls = set(re.findall(r"GOTO\s+(\S+)", body))
        for l in lbls:
            i = [k for k, s in enumerate(starts) if s[1] == l]
            if i:
                a = starts[i[0]][0]
                b = starts[i[0] + 1][0] if i[0] + 1 < len(starts) else len(text)
                if "RA#FrMocked" in text[a:b] or "RA#FrSupport" in text[a:b]:
                    print("follow-up %s sets a flag" % l); bad = 1
        return bad
    return max(one(oi) for oi in op)


def setters(path, value, needles):
    text = re.sub(r"/\*.*?\*/", "", open(path, encoding="latin-1").read(), flags=re.S)
    starts = [(s.start(), s.group("label"), sq(s.group("trig"))) for s in STATE.finditer(text)]
    op = [i for i, (_, _, t) in enumerate(starts) if 'Global("RA#Friend","GLOBAL",%d)' % value in t]
    if len(op) != 1:
        print("%d opening states on RA#Friend %d (want 1)" % (len(op), value))
        return 1
    pos, label, _ = starts[op[0]]
    end = starts[op[0] + 1][0] if op[0] + 1 < len(starts) else len(text)
    body = text[pos:end]
    rs = [(sq(m.group("cond")), m.group("rt"), sq(m.group("act") or "")) for m in REPLY.finditer(body)]
    bad = 0
    need = [sq(n) for n in needles]
    for n in need:
        hit = [r for r in rs if n in r[2]]
        if len(hit) != 1:
            print("%d replies hold %s (want 1)" % (len(hit), n)); bad = 1
        elif 'IncrementGlobal("RA#Friend","GLOBAL",1)' not in hit[0][2]:
            print("the reply that holds %s lacks the counter" % n); bad = 1
    for r in rs:
        if sum(1 for n in need if n in r[2]) > 1:
            print("one reply holds two of the flag settings: %s" % r[2]); bad = 1
        if 'SetGlobal("RA#Fr' in r[2] and not any(n in r[2] for n in need):
            print("a reply sets a flag that is not in the list: %s" % r[2]); bad = 1
    for l in set(re.findall(r"GOTO\s+(\S+)", body)):
        i = [k for k, s in enumerate(starts) if s[1] == l]
        if i:
            a = starts[i[0]][0]
            b = starts[i[0] + 1][0] if i[0] + 1 < len(starts) else len(text)
            if 'SetGlobal("RA#Fr' in text[a:b]:
                print("follow-up %s sets a flag" % l); bad = 1
    return bad


if __name__ == "__main__":
    a = sys.argv
    if a[1] == "order":
        sys.exit(order(a[2]))
    if a[1] == "replies":
        sys.exit(replies(a[2], a[3], a[4]))
    if a[1] == "variants":
        sys.exit(variants(a[2], int(a[3]), a[4]))
    if a[1] == "variants-src":
        sys.exit(variants_src(a[2], a[3], a[4], a[5], a[6]))
    if a[1] == "mock":
        sys.exit(mock(a[2], a[3], int(a[4]) if len(a) > 4 else 7, len(a) > 5 and a[5] == "support", 2 if len(a) > 5 and a[5] == "support" else 1))
    if a[1] == "setters":
        sys.exit(setters(a[2], int(a[3]), a[4:]))
    sys.exit(2)
