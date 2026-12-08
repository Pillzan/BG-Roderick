#!/usr/bin/env python3
"""Read the effects and spells of a CRE V1.0 file (V2 effect records).

Usage:
  cre_fx.py fx FILE                  print "opcode param1 param2 timing" per effect
  cre_fx.py spells FILE              print "known RESREF TYPE" and "mem RESREF" lines
  cre_fx.py profs FILE WEAPPROF.2DA COLUMN
      exit 1 and print the offenders if any opcode 233 pip (param1, proficiency
      id in param2) is above the COLUMN (kit) limit of WEAPPROF.2DA
"""
import struct
import sys


def effects(d):
    off, cnt = struct.unpack_from("<II", d, 0x2C4)
    size = 0x108 if d[0x33] == 1 else 0x30
    for i in range(cnt):
        o = off + i * size
        if size == 0x108:
            op, _tgt, _pow, p1, p2, timing = struct.unpack_from("<IIIiiI", d, o + 8)
        else:
            op, _tgt, p1, p2, timing = struct.unpack_from("<HHiiB", d, o)[0], 0, *struct.unpack_from("<ii", d, o + 4), d[o + 0xC]
        yield op, p1, p2, timing & 0xFF


def main(argv):
    if len(argv) < 3:
        print(__doc__, file=sys.stderr)
        return 2
    d = open(argv[2], "rb").read()
    if d[:8] != b"CRE V1.0":
        print("FAIL: not a CRE V1.0 file")
        return 1
    if argv[1] == "fx":
        for op, p1, p2, t in effects(d):
            print(op, p1, p2, t)
    elif argv[1] == "spells":
        ko, kc = struct.unpack_from("<II", d, 0x2A0)
        for i in range(kc):
            o = ko + i * 16
            res = d[o:o + 8].split(b"\0", 1)[0].decode("ascii")
            print("known", res, struct.unpack_from("<H", d, o + 10)[0])
        mo, mc = struct.unpack_from("<II", d, 0x2B0)
        for i in range(mc):
            o = mo + i * 12
            print("mem", d[o:o + 8].split(b"\0", 1)[0].decode("ascii"))
    elif argv[1] == "profs":
        rows = [l.split() for l in open(argv[3]) if l.strip()]
        col = rows[2].index(argv[4])
        limit = {int(r[1]): int(r[col + 1]) for r in rows[3:] if r[1].isdigit()}
        bad = 0
        for op, p1, p2, _t in effects(d):
            if op == 233:
                if p2 not in limit or p1 > limit[p2]:
                    print("proficiency %d has %d pips, %s allows %s" % (p2, p1, argv[4], limit.get(p2)))
                    bad = 1
        return bad
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
