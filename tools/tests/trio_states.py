#!/usr/bin/env python3
"""Check the opening states of the three-way banters (Roderick, Elara, Isolde) in decompiled dialogue.

Usage: trio_states.py ELARA_DV ISOLDE_DV DELAY FILE.d [FILE.d ...]
  e.g. trio_states.py ED#E2 IS#I2 1200 ED#E2B.d IS#I2B.d RA#RODB.d

Every state whose trigger holds Global("RA#BTrio","GLOBAL",N) is an opening
state. There must be exactly one for each N = 0..3, each with: all three in the
party, valid for party dialogue and awake; CombatCounter(0); !See([ENEMY]); the
timer RA#BTrioTimer expired; GlobalGT on both RA#BElara and RA#BIsolde with
G = 1, 4, 7, 10 (at least 2, 5, 8 and 11 of each pair played); and the counter
and timer actions. Between them the openers must sit in all three files (one
opener each in Roderick's, Elara's and Isolde's banter file at least).
Prints one "check: ..." line per problem; exit 0 = none.
"""
import re
import sys

if len(sys.argv) < 5:
    sys.stderr.write(__doc__)
    sys.exit(2)
elara, isolde, delay = sys.argv[1:4]
files = sys.argv[4:]
counter, timer = "RA#BTrio", "RA#BTrioTimer"
gates = [1, 4, 7, 10]
problems = []
openings = {}  # N -> list of (file, trigger, block)

for path in files:
    name = path.rsplit("/", 1)[-1]
    text = open(path, encoding="latin-1").read()
    for m in re.finditer(r"^IF\s+~(.*?)~\s+THEN\s+BEGIN\s+\S+.*?^END\b", text, re.S | re.M):
        trig = re.sub(r"\s+", "", m.group(1))
        n = re.search(r'Global\("' + re.escape(counter) + r'","GLOBAL",(\d+)\)', trig)
        if n:
            openings.setdefault(int(n.group(1)), []).append(
                (name, trig, re.sub(r"\s+", "", m.group(0))))

for n in range(4):
    got = openings.get(n, [])
    if len(got) != 1:
        problems.append(f"trio banter {n + 1}: {len(got)} opening states keyed on Global({counter},{n}), expected 1")
        continue
    name, trig, block = got[0]
    need = ['InParty("RA#ROD")', 'IsValidForPartyDialogue("RA#ROD")', '!StateCheck("RA#ROD",STATE_SLEEPING)',
            'CombatCounter(0)', '!See([ENEMY])', f'RealGlobalTimerExpired("{timer}","GLOBAL")',
            f'GlobalGT("RA#BElara","GLOBAL",{gates[n]})', f'GlobalGT("RA#BIsolde","GLOBAL",{gates[n]})']
    for dv in (elara, isolde):
        need += [f'InParty("{dv}")', f'IsValidForPartyDialogue("{dv}")', f'!StateCheck("{dv}",STATE_SLEEPING)']
    for s in need:
        if s not in trig:
            problems.append(f"trio banter {n + 1} ({name}): trigger lacks {s}")
    # The decompiler writes 1200 as FOUR_HOURS (TIME.IDS).
    timers = [f'RealSetGlobalTimer("{timer}","GLOBAL",{delay})']
    if delay == "1200":
        timers.append(f'RealSetGlobalTimer("{timer}","GLOBAL",FOUR_HOURS)')
    if f'IncrementGlobal("{counter}","GLOBAL",1)' not in block:
        problems.append(f"trio banter {n + 1} ({name}): opening state lacks IncrementGlobal({counter})")
    if not any(t in block for t in timers):
        problems.append(f"trio banter {n + 1} ({name}): opening state lacks RealSetGlobalTimer({timer}, {delay})")

if sum(len(v) for v in openings.values()) != 4:
    problems.append("more or fewer than 4 opening states in all")
where = {g[0].upper() for v in openings.values() for g in v}
for f in ("RA#RODB.D", "ED#E2B.D", "IS#I2B.D"):
    if f not in where:
        problems.append(f"no trio banter opens in {f[:-2]} (spread the openers over the three files)")

for p in problems:
    print("check: " + p)
sys.exit(1 if problems else 0)
