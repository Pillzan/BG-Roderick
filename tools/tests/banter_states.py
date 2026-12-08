#!/usr/bin/env python3
"""Check the opening states of the Roderick-Elara banters in decompiled dialogue.

Usage: banter_states.py ELARA_DV CHAPTER_GT DELAY FILE.d [FILE.d ...]

Every state whose trigger holds Global("RA#BElara","GLOBAL",N) is an opening
state. There must be exactly one for each N = 0..11, each with the common
triggers and the timer action, and 5-7 of them must sit in the first file named
ED#E2B.d (the rest in RA#RODB.d). Banter 12 (N = 11) also needs the romance or
chapter gate. Prints one "check: ..." line per problem; exit 0 = none.
"""
import re
import sys

dv, chapter_gt, delay = sys.argv[1], sys.argv[2], sys.argv[3]
files = sys.argv[4:]
problems = []
openings = {}  # N -> list of (file, trigger, block)

for path in files:
    name = path.rsplit("/", 1)[-1]
    text = open(path, encoding="latin-1").read()
    for m in re.finditer(r"^IF\s+~(.*?)~\s+THEN\s+BEGIN\s+\S+.*?^END\b", text, re.S | re.M):
        trig = re.sub(r"\s+", "", m.group(1))
        n = re.search(r'Global\("RA#BElara","GLOBAL",(\d+)\)', trig)
        if n:
            openings.setdefault(int(n.group(1)), []).append(
                (name, trig, re.sub(r"\s+", "", m.group(0))))

for n in range(12):
    got = openings.get(n, [])
    if len(got) != 1:
        problems.append(f"banter {n + 1}: {len(got)} opening states keyed on Global(RA#BElara,{n}), expected 1")
        continue
    name, trig, block = got[0]
    need = [
        f'InParty("{dv}")', f'IsValidForPartyDialogue("{dv}")',
        'InParty("RA#ROD")', 'IsValidForPartyDialogue("RA#ROD")',
        f'!StateCheck("{dv}",STATE_SLEEPING)', '!StateCheck("RA#ROD",STATE_SLEEPING)',
        'CombatCounter(0)', 'RealGlobalTimerExpired("RA#BElaraTimer","GLOBAL")',
    ]
    for s in need:
        if s not in trig:
            problems.append(f"banter {n + 1} ({name}): trigger lacks {s}")
    # The decompiler writes 1200 as FOUR_HOURS (TIME.IDS).
    timers = [f'RealSetGlobalTimer("RA#BElaraTimer","GLOBAL",{delay})']
    if delay == "1200":
        timers.append('RealSetGlobalTimer("RA#BElaraTimer","GLOBAL",FOUR_HOURS)')
    if 'IncrementGlobal("RA#BElara","GLOBAL",1)' not in block:
        problems.append(f"banter {n + 1} ({name}): opening state lacks IncrementGlobal(RA#BElara)")
    if not any(t in block for t in timers):
        problems.append(f"banter {n + 1} ({name}): opening state lacks RealSetGlobalTimer(RA#BElaraTimer, {delay})")
    if n == 11:
        for s in ['OR(2)', 'Global("ED#E2RomActive","GLOBAL",1)',
                  f'GlobalGT("CHAPTER","GLOBAL",{chapter_gt})']:
            if s not in trig:
                problems.append(f"banter 12 ({name}): trigger lacks {s}")

in_elara = sum(1 for n in range(12) for g in openings.get(n, []) if g[0].upper().startswith("ED#E2B"))
if not 5 <= in_elara <= 7:
    problems.append(f"{in_elara} banters open in ED#E2B, expected 5-7")
if sum(len(v) for v in openings.values()) != 12:
    problems.append("more or fewer than 12 opening states in all")

for p in problems:
    print("check: " + p)
sys.exit(1 if problems else 0)
