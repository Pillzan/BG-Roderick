#!/usr/bin/env python3
"""Check who says what in the Roderick banters with Elara, with Isolde and the three-way ones.

Usage: banter_speakers.py elara  ED#E2B.d RA#RODB.d             (decompiled dialogue)
       banter_speakers.py isolde IS#I2B.d RA#RODB.d
       banter_speakers.py trio   ED#E2B.d IS#I2B.d RA#RODB.d

elara / isolde: each banter has a known line of hers (ED#E2B or IS#I2B) that must
be in her file and not in Roderick's, and a known Roderick line that must be in
RA#RODB and not in hers (a CHAIN with the speakers mixed up fails here). Banter
11, where a wrong turn once swapped them, is checked line by line.
trio: every line of the four three-way banters, in the order spoken, must be in
the file of its speaker and in neither of the other two.
Any other mode prints this usage and exits 2.
"""
import re
import sys

def load(path):
    return re.sub(r"\s+", " ", open(path, encoding="latin-1").read())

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

# The three-way banters, line by line in the order spoken: (speaker, snippet).
# R = Roderick (RA#RODB), E = Elara (ED#E2B), I = Isolde (IS#I2B).
TRIO = [
    ("R", "walk into an inn"), ("E", "the thief has left by the window"), ("I", "With the spoons"),
    ("R", "out of pure devotion to the company"), ("E", "if there were a precedent"),
    ("I", "under \"unlikely events\""), ("R", "Two critics and no tact between you"),
    ("E", "you shall settle a dispute"), ("I", "charge a fee to hear about the fee"),
    ("R", "only a suggestion with a seal on it"), ("I", "Then name the army"),
    ("R", "remembers your face for ever"), ("E", "You cannot say that, and then advise me to pay"),
    ("R", "losing an argument"), ("I", "cause of death: consistency"), ("E", "you may carry the ink"),
    ("I", "added up the innkeeper's bill again"), ("R", "missed the candles"),
    ("E", "Isolde, he is right"), ("I", "counted it as one"), ("R", "make a ceremony of it"),
    ("E", "Both weeks, by both of us"), ("I", "out-counted the priestess"),
    ("R", "finding his own boots"), ("E", "proud of a friend"),
    ("R", "not have it turned into a joke"), ("E", "My father's forge will need a hand"),
    ("I", "leave the window open"), ("R", "three chairs"), ("E", "I shall knock"),
    ("I", "I shall not knock"), ("R", "Then I'll leave the door on the latch"), ("E", "there will be a door"),
    ("I", "very hard to undo"),
]

def usage():
    sys.stderr.write(__doc__)
    sys.exit(2)

mode = sys.argv[1] if len(sys.argv) > 1 else ""
bad = 0
if mode in ("elara", "isolde") and len(sys.argv) == 4:
    her, rod = load(sys.argv[2]), load(sys.argv[3])
    E, R = (E_ISOLDE, R_ISOLDE) if mode == "isolde" else (E_ELARA, R_ELARA)
    for s in E:
        if s not in her or s in rod:
            print(f"check: banter line not hers, or missing from her file: {s!r}"); bad = 1
    for s in R:
        if s not in rod or s in her:
            print(f"check: banter line not Roderick's, or missing from RA#RODB: {s!r}"); bad = 1
elif mode == "trio" and len(sys.argv) == 5:
    files = {"E": load(sys.argv[2]), "I": load(sys.argv[3]), "R": load(sys.argv[4])}
    names = {"E": "ED#E2B", "I": "IS#I2B", "R": "RA#RODB"}
    for who, s in TRIO:
        if s not in files[who]:
            print(f"check: three-way line missing from {names[who]}: {s!r}"); bad = 1
        for other in files:
            if other != who and s in files[other]:
                print(f"check: three-way line {s!r} is also in {names[other]} (speakers mixed up)"); bad = 1
else:
    usage()
sys.exit(bad)
