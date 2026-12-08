#!/usr/bin/env python3
"""Look at the blocks of a decompiled BAF file.

Usage:
  baf_blocks.py first FILE NEEDLE...   exit 0 if the first block holds every NEEDLE
  baf_blocks.py nth N FILE NEEDLE...   the same for block N (1 = first)
  baf_blocks.py any FILE NEEDLE...     exit 0 if some one block holds every NEEDLE
  baf_blocks.py count FILE NEEDLE...   print how many blocks hold every NEEDLE
NEEDLEs are fixed strings; whitespace in blocks is ignored when comparing.
"""
import re
import sys


def blocks(path):
    text = open(path, encoding="latin-1").read()
    out = []
    for m in re.finditer(r"^IF\b.*?^END\b", text, re.S | re.M):
        out.append(re.sub(r"\s+", "", m.group(0)))
    return out


def holds(block, needles):
    return all(re.sub(r"\s+", "", n) in block for n in needles)


def main(a):
    if len(a) < 3:
        print(__doc__, file=sys.stderr)
        return 2
    cmd = a[1]
    if cmd == "nth":
        n, path, needles = int(a[2]), a[3], a[4:]
        b = blocks(path)
        return 0 if len(b) >= n and holds(b[n - 1], needles) else 1
    path, needles = a[2], a[3:]
    b = blocks(path)
    if cmd == "first":
        return 0 if b and holds(b[0], needles) else 1
    if cmd == "any":
        return 0 if any(holds(x, needles) for x in b) else 1
    if cmd == "count":
        print(sum(1 for x in b if holds(x, needles)))
        return 0
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
