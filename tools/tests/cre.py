#!/usr/bin/env python3
"""Assert fields of a CRE V1.0 file.

Usage: cre.py PATH key=value ...

Keys: xp (0x18), hp_max (0x26), thac0 (0x52), level (0x234), class (0x273),
alignment (0x27b, hex ok), saves (0x54-0x58 as a/b/c/d/e), script_name (0x280),
dialog (0x2cc), small_portrait (0x34), large_portrait (0x3c), override_script (0x248), default_script (0x268, empty = none),
flags (0x10, hex ok), ea (0x270), general (0x271).
Exit 0 when every field matches; exit 1 and print a diff otherwise.
"""
import struct
import sys


def num(text):
    return int(text, 0)


def cstr(data, off, n):
    return data[off:off + n].split(b"\0", 1)[0].decode("ascii")


FIELDS = {
    "xp": (lambda d: struct.unpack_from("<i", d, 0x18)[0], num),
    "hp_max": (lambda d: struct.unpack_from("<H", d, 0x26)[0], num),
    "thac0": (lambda d: d[0x52], num),
    "level": (lambda d: d[0x234], num),
    "class": (lambda d: d[0x273], num),
    "alignment": (lambda d: d[0x27B], num),
    "saves": (lambda d: "/".join(str(b) for b in d[0x54:0x59]), str),
    "script_name": (lambda d: cstr(d, 0x280, 32), str),
    "dialog": (lambda d: cstr(d, 0x2CC, 8), str),
    "small_portrait": (lambda d: cstr(d, 0x34, 8), str),
    "large_portrait": (lambda d: cstr(d, 0x3C, 8), str),
    "override_script": (lambda d: cstr(d, 0x248, 8), str),
    "default_script": (lambda d: cstr(d, 0x268, 8), str),
    "flags": (lambda d: struct.unpack_from("<I", d, 0x10)[0], num),
    "ea": (lambda d: d[0x270], num),
    "general": (lambda d: d[0x271], num),
}


def main(argv):
    if len(argv) < 3:
        print(__doc__, file=sys.stderr)
        return 2
    with open(argv[1], "rb") as fh:
        data = fh.read()
    if data[:8] != b"CRE V1.0":
        print("FAIL: %s is not a CRE V1.0 file" % argv[1])
        return 1
    bad = 0
    for arg in argv[2:]:
        key, _, want = arg.partition("=")
        if key not in FIELDS:
            print("FAIL: unknown key %s" % key)
            return 2
        read, conv = FIELDS[key]
        got, exp = read(data), conv(want)
        if got != exp:
            bad += 1
            print("MISMATCH %s: expected %r, got %r" % (key, exp, got))
    if bad:
        return 1
    print("OK: %d field(s) match in %s" % (len(argv) - 2, argv[1]))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
