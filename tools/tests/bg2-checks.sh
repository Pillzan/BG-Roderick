#!/bin/sh
# Structural checks of the installed BG2:EE component 0 (Shadows of Amn), run by check-install.sh
# while the mod is installed:
#
#   tools/tests/check-install.sh GAME_DIR tools/tests/bg2-files.txt tools/tests/bg2-checks.sh
#
# Decompiles from GAME_DIR/override into a temporary folder (the game folder is
# only read) and asserts that the pieces the in-game checklist relies on are
# there. Exit 0 = pass; otherwise prints "check: <reason>" lines and exits 1.
# Later tasks add assertions as they add files.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
[ -f "$GAME_DIR/chitin.key" ] || { echo "Usage: $0 GAME_DIR" >&2; exit 2; }
WEIDU="$REPO_DIR/tools/weidu/weidu"
OV="$GAME_DIR/override"

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
for x in chitin.key data lang; do ln -s "$GAME_DIR/$x" "$WORK/$x"; done
mkdir "$WORK/out"

FAILED=0
has() { # FILE FIXED-STRING DESCRIPTION
  /usr/bin/grep -qF "$2" "$1" || { echo "check: $3"; FAILED=1; }
}
hasnot() { # FILE FIXED-STRING DESCRIPTION
  ! /usr/bin/grep -qF "$2" "$1" || { echo "check: $3"; FAILED=1; }
}

# Decompile not needed for items and creatures: read the binary fields.
item_effects() { # FILE: "opcode param2 resource" for equipped and ability effects
  python3 -I - "$1" <<'PY'
import struct, sys
d = open(sys.argv[1], "rb").read()
off, = struct.unpack_from("<I", d, 0x6a)
hdr_off, hdr_cnt = struct.unpack_from("<I", d, 0x64)[0], struct.unpack_from("<H", d, 0x68)[0]
total = struct.unpack_from("<H", d, 0x70)[0]
for h in range(hdr_cnt):
    total += struct.unpack_from("<H", d, hdr_off + h * 0x38 + 0x1e)[0]
for i in range(total):
    o = off + i * 0x30
    op, = struct.unpack_from("<H", d, o)
    p1, p2 = struct.unpack_from("<ii", d, o + 4)
    res = d[o + 0x14:o + 0x1c].split(b"\0", 1)[0].decode("ascii")
    print(op, p1, p2, res)
PY
}

# Creature slots: prints "SLOT RESREF QTY1" for every filled slot.
cre_items() { # FILE
  python3 -I - "$1" <<'PY'
import struct, sys
d = open(sys.argv[1], "rb").read()
slots, = struct.unpack_from("<I", d, 0x2b8)
items, = struct.unpack_from("<I", d, 0x2bc)
for s in range(40):
    idx, = struct.unpack_from("<H", d, slots + s * 2)
    if idx == 0xffff:
        continue
    o = items + idx * 0x14
    res = d[o:o + 8].split(b"\0", 1)[0].decode("ascii")
    q1, = struct.unpack_from("<H", d, o + 10)
    print(s, res, q1)
PY
}

# Creature: Human male Chaotic Good Swashbuckler Thief 8, XP 70000, THAC0 17,
# saves 12/12/11/15/13, 38 HP (see lib/bg2.tpa). Kit 0x400C0000 at 0x244 (KITLIST
# SWASHBUCKLER, stored high word first as in every vanilla CRE).
CRE="$GAME_DIR/override/RA#ROD.CRE"
python3 -I "$REPO_DIR/tools/tests/cre.py" "$CRE" xp=70000 class=4 alignment=0x13 level=8 thac0=17 \
  saves=12/12/11/15/13 hp_max=38 script_name=RA#ROD dialog=RA#ROD override_script=RA#ROD \
  default_script= small_portrait=RA#RODS large_portrait=RA#RODL general=1 \
  || { echo "check: RA#ROD.CRE fields wrong"; FAILED=1; }
cre_byte() { od -An -tu1 -j "$1" -N1 "$CRE" | tr -d ' '; }
[ "$(od -An -tx1 -j $((0x244)) -N4 "$CRE" | tr -d ' ')" = 00000c40 ] || { echo "check: RA#ROD.CRE kit is not Swashbuckler"; FAILED=1; }
[ "$(cre_byte $((0x272)))" = 1 ] || { echo "check: RA#ROD.CRE race is not human"; FAILED=1; }
[ "$(cre_byte $((0x275)))" = 1 ] || { echo "check: RA#ROD.CRE gender is not male"; FAILED=1; }
for pair in 238:16 23a:14 23b:12 23c:18 23d:15 23e:13; do
  off=${pair%%:*}; want=${pair##*:}
  [ "$(cre_byte $((0x$off)))" = "$want" ] || { echo "check: RA#ROD.CRE ability at 0x$off is not $want"; FAILED=1; }
done
# Thief skills (base points, 215 = 40 + 7 x 25): DI 30, ST 5, OL 70, MS 5, FT 85, PP 15, HS 5.
[ "$(cre_byte $((0x67)))" -ge 70 ] || { echo "check: RA#ROD.CRE Open Locks below 70"; FAILED=1; }
[ "$(cre_byte $((0x69)))" -ge 85 ] || { echo "check: RA#ROD.CRE Find Traps below 85"; FAILED=1; }
cre_items "$CRE" > "$WORK/rod.items"
/usr/bin/grep -qx '9 RA#LIE2 0' "$WORK/rod.items" || { echo "check: RA#ROD.CRE does not wield RA#LIE2 in weapon slot 1"; FAILED=1; }
/usr/bin/grep -q '^1 LEAT05 ' "$WORK/rod.items" || { echo "check: RA#ROD.CRE does not wear Studded Leather Armor +1 (LEAT05)"; FAILED=1; }
/usr/bin/grep -q '^10 BOW06 ' "$WORK/rod.items" || { echo "check: RA#ROD.CRE has no Shortbow +1 (BOW06) in weapon slot 2"; FAILED=1; }
[ "$(awk '$2=="AROW01" {n+=$3} END {print n+0}' "$WORK/rod.items")" = 80 ] || { echo "check: RA#ROD.CRE does not carry 80 arrows"; FAILED=1; }
/usr/bin/grep -q ' POTN08 3$' "$WORK/rod.items" || { echo "check: RA#ROD.CRE lacks 3 Potions of Healing"; FAILED=1; }
/usr/bin/grep -q ' POTN10 ' "$WORK/rod.items" || { echo "check: RA#ROD.CRE lacks a Potion of Invisibility"; FAILED=1; }
/usr/bin/grep -q ' POTN36 ' "$WORK/rod.items" || { echo "check: RA#ROD.CRE lacks a Potion of Master Thievery"; FAILED=1; }

# The Honest Lie +2: restricted to RA#ROD, +10 Open Locks, +1 save vs. spell, Luck once a day.
LIE="$GAME_DIR/override/RA#LIE2.ITM"
item_effects "$LIE" > "$WORK/lie.fx"
/usr/bin/grep -qx '319 0 11 RA#ROD' "$WORK/lie.fx" || { echo "check: RA#LIE2.ITM has no opcode 319 effect naming exactly RA#ROD"; FAILED=1; }
/usr/bin/grep -qx '90 10 0 ' "$WORK/lie.fx" || { echo "check: RA#LIE2.ITM has no +10 Open Locks equip effect (opcode 90)"; FAILED=1; }
/usr/bin/grep -qx '37 1 0 ' "$WORK/lie.fx" || { echo "check: RA#LIE2.ITM has no +1 save vs. spell equip effect (opcode 37)"; FAILED=1; }
/usr/bin/grep -qx '146 8 1 SPWI209' "$WORK/lie.fx" || { echo "check: RA#LIE2.ITM has no once-a-day Luck (146 SPWI209)"; FAILED=1; }
# Structure: 2 headers (melee, Luck); header 2 is magical (3), 1 charge, recharge flag 0x800,
# first effect 146 SPWI209; no equip effect is a cast spell.
python3 -I - "$LIE" > "$WORK/lie.hdr" <<'PY'
import struct, sys
d = open(sys.argv[1], "rb").read()
ho, hc = struct.unpack_from("<I", d, 0x64)[0], struct.unpack_from("<H", d, 0x68)[0]
fo, eq_first, eq_cnt = struct.unpack_from("<I", d, 0x6a)[0], struct.unpack_from("<H", d, 0x6e)[0], struct.unpack_from("<H", d, 0x70)[0]
print("headers", hc)
if hc >= 2:
    o = ho + 0x38
    first, = struct.unpack_from("<H", d, o + 0x20)
    charges, = struct.unpack_from("<H", d, o + 0x22)
    flags, = struct.unpack_from("<I", d, o + 0x26)
    e = fo + first * 0x30
    op, = struct.unpack_from("<H", d, e)
    res = d[e + 0x14:e + 0x1c].split(b"\0", 1)[0].decode("ascii")
    print("h2", d[o], charges, hex(flags), op, res)
for i in range(eq_first, eq_first + eq_cnt):
    print("eq", struct.unpack_from("<H", d, fo + i * 0x30)[0])
PY
/usr/bin/grep -qx 'headers 2' "$WORK/lie.hdr" || { echo "check: RA#LIE2.ITM does not have exactly 2 ability headers"; FAILED=1; }
/usr/bin/grep -qx 'h2 3 1 0x800 146 SPWI209' "$WORK/lie.hdr" || { echo "check: RA#LIE2.ITM header 2 is not magical, 1 charge, rests recharge, first effect 146 SPWI209"; FAILED=1; }
! /usr/bin/grep -qx 'eq 146' "$WORK/lie.hdr" || { echo "check: RA#LIE2.ITM has an equip effect that casts a spell"; FAILED=1; }
[ "$(od -An -tu4 -j $((0x60)) -N4 "$LIE" | tr -d ' ')" = 2 ] || { echo "check: RA#LIE2.ITM is not enchanted +2"; FAILED=1; }

# Later tasks add assertions below.

exit $FAILED
