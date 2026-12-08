#!/usr/bin/env python3
"""Check who says what in the Roderick banters with Elara or Isolde.

Usage: banter_speakers.py elara|isolde PARTNER.d RA#RODB.d   (decompiled dialogue)

Each banter has a known line of hers (ED#E2B or IS#I2B) that must be in her
file and not in Roderick's, and a known Roderick line that must be in RA#RODB
and not in hers (a CHAIN with the speakers mixed up fails here). Banter 11, where a
wrong turn once swapped them, is checked line by line.
"""
import re
import sys

def load(path):
    return re.sub(r"\s+", " ", open(path, encoding="latin-1").read())

who = sys.argv[1]
elara, rod = load(sys.argv[2]), load(sys.argv[3])
E_ELARA = [
    "Have we acquired another companion", "calling me", "You are kneeling in something",
    "decide what to write in it", "eleven hands without a win", "returns what she borrows",
    "stands above the fourth", "Torm, grant me patience", "dried apples",
    "There is a dog behind you", "Nobody puts it plainly", "What opinions",
    "I shall say the same, and plainly", "You may make one tomorrow",
]
R_ELARA = [
    "humble admirer from three seats away", "put away in order of size", "peerless among padlocks",
    "queue half a day", "Where is the ace", "stolen my line",
    "meant to say that aloud", "Seven Wooden Spoons", "Locks and Keys",
    "Sir Crumbs", "without the bow or the flourish", "where your eyes go",
    "anyone has said that to me before", "Tomorrow, then",
]
E_ISOLDE = [
    "Most were more subtle", "keep a register of such trades", "There is no appeal",
    "I noticed it kindly", "hold nothing but my arms", "first rule of my trade",
    "Jergal asks only that we arrive", "stonemason would charge double",
    "carry something worse than grief", "arithmetic", "neither confirm nor deny",
    "observant, for a man who loses to me at cards", "Filed. Under", "A roof first",
]
R_ISOLDE = [
    "damning review of my", "misadventure with a bad pie", "plot of ground",
    "pure love of the form", "fleecing taverns", "That is a winning hand",
    "Your god tells me the last page", "better than mine. Considerably", "go round it",
    "hedonist under all that black", "impression of a closed door", "swear it by Tymora",
    "nicest thing you", "withdrawn from sale",
]
E, R = (E_ISOLDE, R_ISOLDE) if who == "isolde" else (E_ELARA, R_ELARA)
bad = 0
for s in E:
    if s not in elara or s in rod:
        print(f"check: banter line not hers, or missing from her file: {s!r}"); bad = 1
for s in R:
    if s not in rod or s in elara:
        print(f"check: banter line not Roderick's, or missing from RA#RODB: {s!r}"); bad = 1
sys.exit(bad)
