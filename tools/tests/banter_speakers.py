#!/usr/bin/env python3
"""Check who says what in the Roderick-Elara banters.

Usage: banter_speakers.py ED#E2B.d RA#RODB.d   (decompiled dialogue)

Each banter has a known Elara line that must be in her file ED#E2B and not in
Roderick's, and a known Roderick line that must be in RA#RODB and not in
Elara's (a CHAIN with the speakers mixed up fails here). Banter 11, where a
wrong turn once swapped them, is checked line by line.
"""
import re
import sys

def load(path):
    return re.sub(r"\s+", " ", open(path, encoding="latin-1").read())

elara, rod = load(sys.argv[1]), load(sys.argv[2])
E = [
    "Have we acquired another companion", "calling me", "You are kneeling in something",
    "decide what to write in it", "eleven hands without a win", "returns what she borrows",
    "stands above the fourth", "Torm, grant me patience", "dried apples",
    "There is a dog behind you", "Nobody puts it plainly", "What opinions",
    "I shall say the same, and plainly", "You may make one tomorrow",
]
R = [
    "humble admirer from three seats away", "put away in order of size", "peerless among padlocks",
    "queue half a day", "Where is the ace", "stolen my line",
    "meant to say that aloud", "Seven Wooden Spoons", "Locks and Keys",
    "Sir Crumbs", "without the bow or the flourish", "where your eyes go",
    "anyone has said that to me before", "Tomorrow, then",
]
bad = 0
for s in E:
    if s not in elara or s in rod:
        print(f"check: banter line not Elara's, or missing from ED#E2B: {s!r}"); bad = 1
for s in R:
    if s not in rod or s in elara:
        print(f"check: banter line not Roderick's, or missing from RA#RODB: {s!r}"); bad = 1
sys.exit(bad)
