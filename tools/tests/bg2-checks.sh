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
python3 -I "$REPO_DIR/tools/tests/cre.py" "$CRE" xp=70000 class=4 alignment=0x31 level=8 thac0=17 \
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

# The Honest Lie +2 and +3 (the quest reward, lib/quest.tpa): restricted to RA#ROD, +10 Open Locks,
# +N save vs. spell, Luck N times a day, THAC0 and damage +N (N = the enchantment).
lie_check() { # ITEM ENCHANTMENT
  name=$1; n=$2
  lie="$GAME_DIR/override/$name.ITM"
  item_effects "$lie" > "$WORK/lie.fx"
  /usr/bin/grep -qx '319 0 11 RA#ROD' "$WORK/lie.fx" || { echo "check: $name.ITM has no opcode 319 effect naming exactly RA#ROD"; FAILED=1; }
  /usr/bin/grep -qx '90 10 0 ' "$WORK/lie.fx" || { echo "check: $name.ITM has no +10 Open Locks equip effect (opcode 90)"; FAILED=1; }
  /usr/bin/grep -qx "37 $((n - 1)) 0 " "$WORK/lie.fx" || { echo "check: $name.ITM has no +$((n - 1)) save vs. spell equip effect (opcode 37)"; FAILED=1; }
  [ "$(/usr/bin/grep -c '^37 ' "$WORK/lie.fx")" = 1 ] || { echo "check: $name.ITM must have exactly one opcode 37 effect"; FAILED=1; }
  /usr/bin/grep -qx '146 8 1 SPWI209' "$WORK/lie.fx" || { echo "check: $name.ITM has no Luck ability (146 SPWI209)"; FAILED=1; }
  # Structure: 2 headers (melee, Luck); header 2 is magical (3), N-1 charges, recharge flag 0x800,
  # first effect 146 SPWI209; no equip effect is a cast spell; header 1 has THAC0 and damage +N.
  python3 -I - "$lie" > "$WORK/lie.hdr" <<'PY'
import struct, sys
d = open(sys.argv[1], "rb").read()
ho, hc = struct.unpack_from("<I", d, 0x64)[0], struct.unpack_from("<H", d, 0x68)[0]
fo, eq_first, eq_cnt = struct.unpack_from("<I", d, 0x6a)[0], struct.unpack_from("<H", d, 0x6e)[0], struct.unpack_from("<H", d, 0x70)[0]
print("headers", hc)
print("h1", struct.unpack_from("<h", d, ho + 0x14)[0], struct.unpack_from("<h", d, ho + 0x1a)[0])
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
  /usr/bin/grep -qx 'headers 2' "$WORK/lie.hdr" || { echo "check: $name.ITM does not have exactly 2 ability headers"; FAILED=1; }
  /usr/bin/grep -qx "h1 $n $n" "$WORK/lie.hdr" || { echo "check: $name.ITM melee header is not THAC0 +$n and damage +$n"; FAILED=1; }
  /usr/bin/grep -qx "h2 3 $((n - 1)) 0x800 146 SPWI209" "$WORK/lie.hdr" || { echo "check: $name.ITM header 2 is not magical, $((n - 1)) charges, rests recharge, first effect 146 SPWI209"; FAILED=1; }
  ! /usr/bin/grep -qx 'eq 146' "$WORK/lie.hdr" || { echo "check: $name.ITM has an equip effect that casts a spell"; FAILED=1; }
  [ "$(od -An -tu4 -j $((0x60)) -N4 "$lie" | tr -d ' ')" = "$n" ] || { echo "check: $name.ITM is not enchanted +$n"; FAILED=1; }
}
lie_check RA#LIE2 2
lie_check RA#LIE3 3

# Proficiencies stay within the SWASHBUCKLER column of WEAPPROF.2DA; the kit bonuses
# of CLABTH04.2DA levels 1-8 are baked in: AC +2, damage +1, THAC0 +1, Set Snare
# known once and memorized twice.
(cd "$WORK" && "$WEIDU" --game . --out out --biff-get WEAPPROF.2DA) >"$WORK/biff.log" 2>&1
[ -s "$WORK/out/WEAPPROF.2DA" ] || { echo "check: could not extract WEAPPROF.2DA"; FAILED=1; }
python3 -I "$REPO_DIR/tools/tests/cre_fx.py" profs "$CRE" "$WORK/out/WEAPPROF.2DA" SWASHBUCKLER \
  || { echo "check: RA#ROD.CRE has a weapon proficiency above its kit limit"; FAILED=1; }
python3 -I "$REPO_DIR/tools/tests/cre_fx.py" fx "$CRE" > "$WORK/rod.fx"
python3 -I "$REPO_DIR/tools/tests/cre_fx.py" spells "$CRE" > "$WORK/rod.spells"
for want in '0 2 0 9' '73 1 0 9' '278 1 0 9'; do
  [ "$(/usr/bin/grep -cx "$want" "$WORK/rod.fx")" = 1 ] || { echo "check: RA#ROD.CRE must have exactly one kit effect '$want' (opcode value mode timing)"; FAILED=1; }
done
[ "$(/usr/bin/grep -cx 'known SPCL412 2' "$WORK/rod.spells")" = 1 ] || { echo "check: RA#ROD.CRE does not know Set Snare (SPCL412, innate) once"; FAILED=1; }
[ "$(/usr/bin/grep -cx 'mem SPCL412' "$WORK/rod.spells")" = 2 ] || { echo "check: RA#ROD.CRE does not have Set Snare memorized twice"; FAILED=1; }

# Later tasks add assertions below.

# ----------------------------------------------------------------------------
# Task 3: recruitment at the Docks, post and joined dialogue, NPC table rows.
# ----------------------------------------------------------------------------
decomp() { # NAME.EXT in override -> $WORK/out/NAME.d or NAME.baf
  # WeiDU looks for lang/ in the current directory, so run it inside $WORK.
  (cd "$WORK" && "$WEIDU" --game . --use-lang en_US --out out "$OV/$1") >"$WORK/decomp.log" 2>&1
  case "$1" in
    *.DLG) want="$WORK/out/${1%.DLG}.d" ;;
    *) want="$WORK/out/${1%.BCS}.baf" ;;
  esac
  [ -s "$want" ] || { echo "check: could not decompile $1"; FAILED=1; return 1; }
}

# Settings of lib/config.tpa: read from there, not repeated here (cfg NAME, pt STEM = "[x.y]").
CFG="$REPO_DIR/RA_Roderick/lib/config.tpa"
cfg() { awk -v k="$1" '$1 == "OUTER_SET" && $2 == k {print $4; exit}' "$CFG"; }
pt() { echo "[$(cfg ra_q_$1_x).$(cfg ra_q_$1_y)]"; }

# NPC tables: post, join and dream files; banter file.
/usr/bin/grep -qE '^RA#ROD[[:space:]]+RA#RODP[[:space:]]+RA#RODJ[[:space:]]+RA#RODD([[:space:]]|$)' "$OV/PDIALOG.2DA" \
  || { echo "check: PDIALOG.2DA has no RA#ROD row (RA#RODP RA#RODJ RA#RODD)"; FAILED=1; }
/usr/bin/grep -qE '^RA#ROD[[:space:]]+RA#RODB([[:space:]]|$)' "$OV/INTERDIA.2DA" \
  || { echo "check: INTERDIA.2DA has no RA#ROD RA#RODB row"; FAILED=1; }

# The Docks script: the spawn block is the first block, keyed on RA#Spawned and
# CHAPTER only (no area-entry trigger), and creates Roderick and both collectors.
if decomp AR0300.BCS; then
  AR="$WORK/out/AR0300.baf"
  awk '/^END/ {print; exit} {print}' "$AR" > "$WORK/spawn.block"
  has "$WORK/spawn.block" 'Global("RA#Spawned","GLOBAL",0)' "AR0300.BCS: the first block is not the RA#Spawned spawn block"
  has "$WORK/spawn.block" 'GlobalGT("CHAPTER","GLOBAL",' "AR0300.BCS: spawn block is not gated on CHAPTER"
  has "$WORK/spawn.block" 'CreateCreature("RA#ROD",' "AR0300.BCS: spawn block does not create RA#ROD"
  has "$WORK/spawn.block" 'CreateCreature("RA#DEBT1",' "AR0300.BCS: spawn block does not create RA#DEBT1"
  has "$WORK/spawn.block" 'CreateCreature("RA#DEBT2",' "AR0300.BCS: spawn block does not create RA#DEBT2"
  has "$WORK/spawn.block" 'SetGlobal("RA#Spawned","GLOBAL",1)' "AR0300.BCS: spawn block does not set RA#Spawned"
  for bad in OnCreation AreaCheck Entered 'See(' Range InParty; do
    hasnot "$WORK/spawn.block" "$bad" "AR0300.BCS: spawn block has an area-entry style trigger ($bad)"
  done
  if /usr/bin/grep -qi '^~ED_ELARA/ED_ELARA.TP2~' "$GAME_DIR/WeiDU.log" 2>/dev/null; then
    has "$AR" 'ED#E2CarNote' "AR0300.BCS lost Elara's ED#E2 blocks (ED_Elara is installed)"
  fi
  [ "$(/usr/bin/grep -c 'RA#Spawned' "$AR")" -le 2 ] || { echo "check: AR0300.BCS has the RA#Spawned block more than once"; FAILED=1; }
fi

# Pre-join dialogue and the debt collectors' states.
for f in RA#ROD.DLG RA#DEBT.DLG RA#RODP.DLG RA#RODJ.DLG RA#RODB.DLG; do decomp "$f"; done
D="$WORK/out"
python3 -I "$REPO_DIR/tools/tests/dlg_outcomes.py" 1,2,3,4,5,6 "$D/RA#DEBT.d" "$D/RA#ROD.d" \
  || { echo "check: a recruitment outcome does not set RA#Recruit or never reaches JoinParty()"; FAILED=1; }
for n in 1 2 3 4 6; do
  cat "$D/RA#DEBT.d" "$D/RA#ROD.d" | /usr/bin/grep -qF "SetGlobal(\"RA#Recruit\",\"GLOBAL\",$n)" \
    || { echo "check: nothing sets RA#Recruit to $n"; FAILED=1; }
done
has "$D/RA#DEBT.d" 'CheckStatGT(Player1,' "RA#DEBT.d: mediation has no Charisma check"
/usr/bin/grep -qE 'CheckStatGT\(Player1,[0-9]+,CHR\)' "$D/RA#DEBT.d" || { echo "check: mediation check is not Charisma"; FAILED=1; }
has "$D/RA#DEBT.d" 'PartyGoldGT(' "RA#DEBT.d: the bribe reply has no PartyGoldGT"
# Hobb at RA#Scene 1 (talk broken off): a starting state with the Scene 1 trigger offers the choice.
tr '\n' ' ' < "$D/RA#DEBT.d" | /usr/bin/grep -qE 'IF ~[[:space:]]*Global\("RA#Scene","GLOBAL",1\)[[:space:]]*~ THEN BEGIN' \
  || { echo "check: RA#DEBT.d has no starting state for RA#Scene 1 (debt_hub)"; FAILED=1; }
has "$D/RA#DEBT.d" 'DestroyGold(' "RA#DEBT.d: the payment does not DestroyGold"
has "$D/RA#DEBT.d" 'TakePartyGold(300)' "RA#DEBT.d: the bribe reply does not take the bribe (config: ra_bribe 300)"
has "$D/RA#DEBT.d" 'SetGlobal("RA#Exposed","GLOBAL",1)' "RA#DEBT.d: exposing the cheat does not set RA#Exposed"
has "$D/RA#ROD.d" 'SetGlobal("RA#Met","GLOBAL",1)' "RA#ROD.d: first talk does not set RA#Met"
has "$D/RA#ROD.d" 'JoinParty()' "RA#ROD.d: no JoinParty()"
has "$D/RA#ROD.d" 'SetGlobal("RA#KickedOut","GLOBAL",0)' "RA#ROD.d: joining does not clear RA#KickedOut"

# Post dialogue: rejoin, wait here (nothing moves), go back to the Sea's Bounty (AR0313).
has "$D/RA#RODP.d" 'JoinParty()' "RA#RODP.d: no rejoin"
has "$D/RA#RODP.d" 'SetGlobal("RA#KickedOut","GLOBAL",1)' "RA#RODP.d: waiting does not set RA#KickedOut"
[ "$(/usr/bin/grep -c 'MoveGlobal(' "$D/RA#RODP.d")" = 1 ] || { echo "check: RA#RODP.d must have exactly one MoveGlobal (go back to the Sea's Bounty)"; FAILED=1; }
has "$D/RA#RODP.d" 'MoveGlobal("AR0313",Myself,[480.576])' "RA#RODP.d: go back does not move him to ra_wait_area (AR0313 480.576)"
/usr/bin/grep -qE '!Global\("CHAPTER","GLOBAL",[0-9]+\)' "$D/RA#RODP.d" || { echo "check: RA#RODP.d: wait here is not closed in chapters 4 and 5"; FAILED=1; }

# Scripts: the collectors start the scene, leave, and fight; Roderick finishes it.
decomp RA#DEBT.BCS && {
  B="$WORK/out/RA#DEBT.baf"
  has "$B" 'StartDialogNoSet([PC])' "RA#DEBT.BCS: collector does not start the scene"
  has "$B" 'Range([PC],10)' "RA#DEBT.BCS: scene start has no range"
  has "$B" 'EscapeArea()' "RA#DEBT.BCS: collectors never leave"
  has "$B" 'GlobalTimerExpired("RA#WalkTimer","GLOBAL")' "RA#DEBT.BCS: no walk-away timer"
  has "$B" 'SetGlobal("RA#Recruit","GLOBAL",5)' "RA#DEBT.BCS: walk-away never sets RA#Recruit 5"
  has "$B" 'GlobalTimerExpired("RA#FightTimer","GLOBAL")' "RA#DEBT.BCS: collectors stay hostile forever (no fight timer)"
}
decomp RA#ROD.BCS && {
  B="$WORK/out/RA#ROD.baf"
  has "$B" 'StartDialogNoSet([PC])' "RA#ROD.BCS: Roderick never starts his offer"
  has "$B" 'Exists("RA#DEBT1")' "RA#ROD.BCS: scene end is not tied to the collectors"
  has "$B" 'Dead("RA#DEBT2")' "RA#ROD.BCS: scene end ignores dead collectors"
}

# Collectors: low-level human fighters, no joinable settings.
python3 -I "$REPO_DIR/tools/tests/cre.py" "$OV/RA#DEBT1.CRE" script_name=RA#DEBT1 dialog=RA#DEBT override_script=RA#DEBT general=1 ea=128 \
  || { echo "check: RA#DEBT1.CRE fields wrong"; FAILED=1; }
python3 -I "$REPO_DIR/tools/tests/cre.py" "$OV/RA#DEBT2.CRE" script_name=RA#DEBT2 dialog= override_script=RA#DEBT general=1 ea=128 \
  || { echo "check: RA#DEBT2.CRE fields wrong"; FAILED=1; }
[ "$(od -An -tx2 -j $((0x28)) -N2 "$OV/RA#DEBT1.CRE" | tr -d ' ')" = 6100 ] || { echo "check: RA#DEBT1.CRE is not a human fighter animation (0x6100)"; FAILED=1; }
[ "$(od -An -tx2 -j $((0x28)) -N2 "$OV/RA#DEBT2.CRE" | tr -d ' ')" = 6100 ] || { echo "check: RA#DEBT2.CRE is not a human fighter animation (0x6100)"; FAILED=1; }

# Read-only, whichever of the two mods is installed: nothing of Roderick's sets or
# raises a global or timer of Elara's or Isolde's (sources are checked, not the
# installed files, so this runs with Elara only, Isolde only, both or neither).
if /usr/bin/grep -rEq '(SetGlobal|IncrementGlobal|SetGlobalTimer|RealSetGlobalTimer)\("(ED|IS)#' "$REPO_DIR/RA_Roderick" --include='*.d' --include='*.baf' --include='*.tpa'; then
  echo "check: Roderick's sources write an ED# or IS# global or timer"; FAILED=1
fi

# ----------------------------------------------------------------------------
# Task 6: the twelve banters with Elara (bg2/dlg/elara.d), only when Elara's
# banter file exists. They never write an ED# global; Roderick reads them only.
# ----------------------------------------------------------------------------
if [ -f "$OV/ED#E2B.DLG" ]; then
  if [ -f "$GAME_DIR/EET/EET.tp2" ]; then ELARA_DV='ED#ELARA'; CH3=15; else ELARA_DV='ED#E2'; CH3=3; fi
  decomp ED#E2B.DLG && {
    python3 -I "$REPO_DIR/tools/tests/banter_states.py" RA#BElara ED#E2B ED#E2RomActive "$ELARA_DV" "$CH3" 1200 \
      "$WORK/out/ED#E2B.d" "$WORK/out/RA#RODB.d" || FAILED=1
    # Banter 12 branches on her romance: variant for 1 and for every other value.
    python3 -I "$REPO_DIR/tools/tests/banter_speakers.py" elara "$WORK/out/ED#E2B.d" "$WORK/out/RA#RODB.d" || FAILED=1
    pos=$(/usr/bin/grep -cE '(^|[^!])Global\("ED#E2RomActive","GLOBAL",1\)' "$WORK/out/RA#RODB.d")
    neg=$(/usr/bin/grep -cF '!Global("ED#E2RomActive","GLOBAL",1)' "$WORK/out/RA#RODB.d")
    [ "$pos" -ge 2 ] && [ "$neg" -ge 1 ] || { echo "check: RA#RODB: banter 12 has no ED#E2RomActive 1 / not 1 branch"; FAILED=1; }
  }
  ! /usr/bin/grep -qE '(SetGlobal|IncrementGlobal|SetGlobalTimer|RealSetGlobalTimer)\("(ED|IS)#' "$WORK/out/RA#RODB.d" || { echo "check: RA#RODB.DLG writes an ED# or IS# global"; FAILED=1; }
  /usr/bin/grep -qE '^@4000 ' "$REPO_DIR/RA_Roderick/tra/english/bg2_elara.tra" || { echo "check: tra/english/bg2_elara.tra has no @4000"; FAILED=1; }
else
  echo "note: ED#E2B.DLG not in override: Elara banter checks skipped"
fi

# ----------------------------------------------------------------------------
# Task 7: the twelve banters with Isolde (bg2/dlg/isolde.d), only when her
# banter file exists. Roderick reads IS#I2RomActive and never writes an IS# global
# or reads her rivalry globals.
# ----------------------------------------------------------------------------
if [ -f "$OV/IS#I2B.DLG" ]; then
  if [ -f "$GAME_DIR/EET/EET.tp2" ]; then ISOLDE_DV='IS#ISOL'; CH3=15; else ISOLDE_DV='IS#I2'; CH3=3; fi
  decomp IS#I2B.DLG && {
    python3 -I "$REPO_DIR/tools/tests/banter_states.py" RA#BIsolde IS#I2B IS#I2RomActive "$ISOLDE_DV" "$CH3" 1200 \
      "$WORK/out/IS#I2B.d" "$WORK/out/RA#RODB.d" || FAILED=1
    python3 -I "$REPO_DIR/tools/tests/banter_speakers.py" isolde "$WORK/out/IS#I2B.d" "$WORK/out/RA#RODB.d" || FAILED=1
    # Banter 12 branches on her romance: variant for 1 and for every other value.
    pos=$(/usr/bin/grep -cE '(^|[^!])Global\("IS#I2RomActive","GLOBAL",1\)' "$WORK/out/RA#RODB.d")
    neg=$(/usr/bin/grep -cF '!Global("IS#I2RomActive","GLOBAL",1)' "$WORK/out/RA#RODB.d")
    [ "$pos" -ge 2 ] && [ "$neg" -ge 1 ] || { echo "check: RA#RODB: banter 12 has no IS#I2RomActive 1 / not 1 branch"; FAILED=1; }
  }
  ! /usr/bin/grep -qE '(SetGlobal|IncrementGlobal|SetGlobalTimer|RealSetGlobalTimer)\("IS#' "$WORK/out/RA#RODB.d" \
    || { echo "check: RA#RODB.DLG writes an IS# global"; FAILED=1; }
  /usr/bin/grep -qE '^@4300 ' "$REPO_DIR/RA_Roderick/tra/english/bg2_isolde.tra" || { echo "check: tra/english/bg2_isolde.tra has no @4300"; FAILED=1; }
else
  echo "note: IS#I2B.DLG not in override: Isolde banter checks skipped"
fi

# ----------------------------------------------------------------------------
# Task 8: the four three-way banters (bg2/dlg/trio.d), only when both banter
# files exist. They read RA#BElara and RA#BIsolde and write only RA#BTrio and
# RA#BTrioTimer. Without both mods the installer prints the note @10 and the
# checks skip. (The case of only one mod installed is covered by the static
# check below: the tpa compiles trio.d only if both files exist.)
# ----------------------------------------------------------------------------
if [ -f "$OV/ED#E2B.DLG" ] && [ -f "$OV/IS#I2B.DLG" ]; then
  if [ -f "$GAME_DIR/EET/EET.tp2" ]; then ELARA_DV='ED#ELARA'; ISOLDE_DV='IS#ISOL'; else ELARA_DV='ED#E2'; ISOLDE_DV='IS#I2'; fi
  decomp ED#E2B.DLG && decomp IS#I2B.DLG && decomp RA#RODB.DLG && {
    python3 -I "$REPO_DIR/tools/tests/trio_states.py" "$ELARA_DV" "$ISOLDE_DV" 1200 \
      "$WORK/out/ED#E2B.d" "$WORK/out/IS#I2B.d" "$WORK/out/RA#RODB.d" || FAILED=1
    python3 -I "$REPO_DIR/tools/tests/banter_speakers.py" trio \
      "$WORK/out/ED#E2B.d" "$WORK/out/IS#I2B.d" "$WORK/out/RA#RODB.d" || FAILED=1
  }
  /usr/bin/grep -qE '^@4600 ' "$REPO_DIR/RA_Roderick/tra/english/bg2_trio.tra" || { echo "check: tra/english/bg2_trio.tra has no @4600"; FAILED=1; }
else
  echo "note: ED#E2B.DLG and IS#I2B.DLG are not both in override: three-way banter checks skipped"
fi
# Static: the tpa compiles trio.d only when BOTH banter files exist, and prints the
# skip note @10 otherwise.
/usr/bin/grep -qE 'FILE_EXISTS_IN_GAME ~ED#E2B\.DLG~[[:space:]]+AND[[:space:]]+FILE_EXISTS_IN_GAME ~IS#I2B\.DLG~' "$REPO_DIR/RA_Roderick/lib/bg2.tpa" \
  || { echo "check: lib/bg2.tpa does not compile trio.d only if both ED#E2B.DLG and IS#I2B.DLG exist"; FAILED=1; }
/usr/bin/grep -qE '^@10 ' "$REPO_DIR/RA_Roderick/tra/english/setup.tra" || { echo "check: setup.tra has no @10 (trio skip note)"; FAILED=1; }

# Roderick never reads or writes Isolde's rivalry globals (IS#Riv...).
if /usr/bin/grep -rq 'IS#Riv' "$REPO_DIR/RA_Roderick" "$REPO_DIR/tools/tests" --exclude=bg2-checks.sh; then
  echo "check: a Roderick file mentions an IS#Riv global"; FAILED=1
fi

# ----------------------------------------------------------------------------
# Quest "The Price of Freedom", task 1: the letter (Roderick's joined talk and
# start blocks), Gerrit Voss in the Sea's Bounty (AR0313). Chapter numbers: 2 is
# CHAPTER 2 on BG2:EE and 14 on EET, so the start tests GlobalGT 1 / 13.
# ----------------------------------------------------------------------------
if [ -f "$GAME_DIR/EET/EET.tp2" ]; then Q_GT=13; Q_CH4=16; Q_CH5=17; Q_CH7=19; else Q_GT=1; Q_CH4=4; Q_CH5=5; Q_CH7=7; fi
BLKQ="python3 -I $REPO_DIR/tools/tests/baf_blocks.py"
REACH="python3 -I $REPO_DIR/tools/tests/dlg_reach.py"
PAUSE1="!Global(\"CHAPTER\",\"GLOBAL\",$Q_CH4)"
PAUSE2="!Global(\"CHAPTER\",\"GLOBAL\",$Q_CH5)"

# Roderick's script: the start timer, the start block, the note block.
if decomp RA#ROD.BCS; then
  B="$WORK/out/RA#ROD.baf"
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#PoF","GLOBAL",0)' 'Global("RA#PoFTimerOn","GLOBAL",0)' 'SetGlobal("RA#PoFTimerOn","GLOBAL",1)' 'SetGlobalTimer("RA#PoFStart","GLOBAL",TWO_DAYS)' "$PAUSE1" "$PAUSE2" \
    || { echo "check: RA#ROD.BCS has no block that starts the two-day timer RA#PoFStart once"; FAILED=1; }
  $BLKQ any "$B" 'InParty("RA#ROD")' 'Global("RA#PoF","GLOBAL",0)' 'GlobalGT("CHAPTER","GLOBAL",'$Q_GT')' 'GlobalTimerExpired("RA#PoFStart","GLOBAL")' '!ActuallyInCombat()' \
      'AreaType(CITY)' 'IsValidForPartyDialogue("RA#ROD")' 'StartDialogNoSet(Player1)' "$PAUSE1" "$PAUSE2" \
    || { echo "check: RA#ROD.BCS has no start block (RA#PoF 0, CHAPTER above $Q_GT, timer expired, in the party, no combat)"; FAILED=1; }
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",1)' 'Dead("RA#VOSS")' 'PartyHasItem("RA#NOTE1")' 'SetGlobal("RA#PoF","GLOBAL",2)' 'AddJournalEntry(' \
    || { echo "check: RA#ROD.BCS has no block that sets RA#PoF 2 when the party picks up Voss's note"; FAILED=1; }
  # Pause: every quest block of his script is quiet in chapters 4 and 5.
  all=$($BLKQ count "$B" 'RA#PoF"')
  quiet=$($BLKQ count "$B" 'RA#PoF"' "$PAUSE1" "$PAUSE2")
  quiet=$((quiet + $($BLKQ count "$B" 'RA#PoFPauseNote')))  # the note that the search waits is meant to fire in chapter 4
  quiet=$((quiet + $($BLKQ count "$B" 'RA#Friend' 'RA#PoF"')))  # friendship raise and skip blocks read RA#PoF and run in every chapter (no pause)
  [ "$all" = "$quiet" ] && [ "$all" -ge 3 ] || { echo "check: RA#ROD.BCS: a quest block (RA#PoF) is not paused in chapters 4 and 5 ($quiet of $all)"; FAILED=1; }
fi

# The letter: joined dialogue states for RA#PoF 0 (warm and cold), ending in RA#PoF 1 and a journal entry.
if decomp RA#RODJ.DLG; then
  J="$WORK/out/RA#RODJ.d"
  $REACH "$J" 'Global\("RA#PoF","GLOBAL",0\)Global\("RA#PoFTimerOn","GLOBAL",1\)GlobalTimerExpired\("RA#PoFStart","GLOBAL"\)GlobalGT\("CHAPTER","GLOBAL",'$Q_GT'\)' 'SetGlobal("RA#PoF","GLOBAL",1)' \
    || { echo "check: RA#RODJ.DLG: the letter talk does not reach SetGlobal RA#PoF 1"; FAILED=1; }
  [ "$($REACH "$J" --count 'Global\("RA#PoF","GLOBAL",0\)Global\("RA#PoFTimerOn","GLOBAL",1\)GlobalTimerExpired')" -ge 2 ] || \
    { echo "check: RA#RODJ.DLG: the letter talk needs a warm and a cold opening"; FAILED=1; }
  has "$J" 'UNSOLVED_JOURNAL' "RA#RODJ.d: the letter talk adds no journal entry"
  /usr/bin/grep -qF "$PAUSE1" "$J" && /usr/bin/grep -qF "$PAUSE2" "$J" \
    || { echo "check: RA#RODJ.d: the letter talk is not paused in chapters 4 and 5"; FAILED=1; }
fi

# Voss: the Sea's Bounty script creates him once, only at RA#PoF 1.
if decomp AR0313.BCS; then
  B="$WORK/out/AR0313.baf"
  [ "$($BLKQ count "$B" 'CreateCreature("RA#VOSS",')" = 1 ] || { echo "check: AR0313.BCS must create RA#VOSS in exactly one block"; FAILED=1; }
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",1)' '!Exists("RA#VOSS")' '!Dead("RA#VOSS")' 'InParty("RA#ROD")' 'CreateCreature("RA#VOSS",[816.348],W)' "$PAUSE1" "$PAUSE2" \
    || { echo "check: AR0313.BCS: the Voss block needs RA#PoF 1, !Exists, !Dead, Roderick in the party, the pause guards and the config point [816.348]"; FAILED=1; }
  has "$B" 'Global("MarcusSpawn","GLOBAL",1)' "AR0313.BCS lost the vanilla blocks"
fi

# Voss himself: creature, note in the inventory (droppable), dialogue, script.
python3 -I "$REPO_DIR/tools/tests/cre.py" "$OV/RA#VOSS.CRE" script_name=RA#VOSS dialog=RA#VOSS override_script=RA#VOSS default_script= ea=128 general=1 \
  || { echo "check: RA#VOSS.CRE fields wrong"; FAILED=1; }
python3 -I - "$OV/RA#VOSS.CRE" <<'PYEOF' || { echo "check: RA#VOSS.CRE does not carry RA#NOTE1 as a droppable item"; FAILED=1; }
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
    flags, = struct.unpack_from("<I", d, o + 0x10)
    if res.upper() == "RA#NOTE1":
        sys.exit(0 if flags & 0x8 == 0 else 1)   # 0x8 = undroppable
sys.exit(1)
PYEOF
python3 -I - "$OV/RA#NOTE1.ITM" <<'PYEOF' || { echo "check: RA#NOTE1.ITM is critical or not movable"; FAILED=1; }
import struct, sys
d = open(sys.argv[1], "rb").read()
flags, = struct.unpack_from("<I", d, 0x18)
sys.exit(0 if flags & 0x1 == 0 and flags & 0x4 else 1)
PYEOF
if decomp RA#VOSS.DLG; then
  V="$WORK/out/RA#VOSS.d"
  /usr/bin/grep -q '^IF ~[[:space:]]*!IsValidForPartyDialogue("RA#ROD")' "$V" || { echo "check: RA#VOSS.d has no state for a party without Roderick"; FAILED=1; }
  for n in 1 2 3 4 5 6; do
    [ "$($REACH "$V" --count 'Global\("RA#PoF","GLOBAL",1\)Global\("RA#Recruit","GLOBAL",'$n'\)')" = 1 ] \
      || { echo "check: RA#VOSS.d needs exactly one first-meeting state for RA#Recruit $n"; FAILED=1; }
    $REACH "$V" 'Global\("RA#PoF","GLOBAL",1\)Global\("RA#Recruit","GLOBAL",'$n'\)' 'SetGlobal("RA#PoF","GLOBAL",2)' \
      || { echo "check: RA#VOSS.d: the first meeting for RA#Recruit $n does not reach RA#PoF 2"; FAILED=1; }
  done
  # Any other value still gets a first meeting (no dead end).
  $REACH "$V" '^Global\("RA#PoF","GLOBAL",1\)!Global\("CHAPTER","GLOBAL",'$Q_CH4'\)!Global\("CHAPTER","GLOBAL",'$Q_CH5'\)$' 'SetGlobal("RA#PoF","GLOBAL",2)' \
    || { echo "check: RA#VOSS.d has no fallback first meeting"; FAILED=1; }
  has "$V" 'UNSOLVED_JOURNAL' "RA#VOSS.d: Voss's lead adds no journal entry"
fi
if decomp RA#VOSS.BCS; then
  B="$WORK/out/RA#VOSS.baf"
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",1)' 'IsValidForPartyDialogue("RA#ROD")' 'StartDialogNoSet([PC])' "$PAUSE1" "$PAUSE2" \
    || { echo "check: RA#VOSS.BCS does not start the talk only at RA#PoF 1 with Roderick valid for party dialogue"; FAILED=1; }
  ! /usr/bin/grep -q 'InParty' "$B" || { echo "check: RA#VOSS.BCS tests InParty: his talks CHAIN Roderick's lines, so it must be IsValidForPartyDialogue"; FAILED=1; }
fi

# ----------------------------------------------------------------------------
# Quest step 3: the warehouse on the Docks (AR0300), the smugglers, the ledger.
# Chapter 6 is CHAPTER 6 on BG2:EE and 18 on EET.
# ----------------------------------------------------------------------------
if [ -f "$GAME_DIR/EET/EET.tp2" ]; then Q_CH6=18; Q_CH6M=17; else Q_CH6=6; Q_CH6M=5; fi
WARE="$(cfg ra_q_ware_x),$(cfg ra_q_ware_y),$(cfg ra_q_ware_range)"
[ "$(cfg ra_q_ware_range)" = 25 ] || { echo "check: ra_q_ware_range is not 25 (engine range units are about one search-map cell)"; FAILED=1; }
if decomp AR0300.BCS; then
  B="$WORK/out/AR0300.baf"
  has "$B" 'Global("RA#Spawned","GLOBAL",0)' "AR0300.BCS lost the recruitment spawn block"
  # Both tiers: night, Roderick in the party, RA#PoF 2, a member near the door, the pause guards,
  # !Exists and !Dead for every smuggler; they set RA#PoFTier and RA#PoF 3.
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",2)' 'InParty("RA#ROD")' 'TimeOfDay(NIGHT)' "GlobalLT(\"CHAPTER\",\"GLOBAL\",$Q_CH6)" \
      '!Exists("RA#SMUG1")' '!Dead("RA#SMUG1")' '!Exists("RA#SMUG2")' '!Dead("RA#SMUG2")' '!Exists("RA#SMUG3")' '!Dead("RA#SMUG3")' \
      "NearLocation(Player1,$WARE)" "NearLocation(Player6,$WARE)" "$PAUSE1" "$PAUSE2" \
      'SetGlobal("RA#PoFTier","GLOBAL",0)' 'SetGlobal("RA#PoF","GLOBAL",3)' \
      'CreateCreature("RA#SMUG1",[3310.1215]' 'CreateCreature("RA#SMUG2",[3345.1200]' 'CreateCreature("RA#SMUG3",[3335.1240]' \
    || { echo "check: AR0300.BCS: the tier-0 smuggler block (RA#PoF 2, night, chapter below $Q_CH6, three smugglers, RA#PoFTier 0, RA#PoF 3) is wrong"; FAILED=1; }
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",2)' 'InParty("RA#ROD")' 'TimeOfDay(NIGHT)' "GlobalGT(\"CHAPTER\",\"GLOBAL\",$Q_CH6M)" \
      '!Exists("RA#SMUB1")' '!Dead("RA#SMUB1")' '!Exists("RA#SMUB2")' '!Dead("RA#SMUB2")' '!Exists("RA#SMUB3")' '!Dead("RA#SMUB3")' '!Exists("RA#SMUB4")' '!Dead("RA#SMUB4")' \
      "NearLocation(Player1,$WARE)" "$PAUSE1" "$PAUSE2" \
      'SetGlobal("RA#PoFTier","GLOBAL",1)' 'SetGlobal("RA#PoF","GLOBAL",3)' \
      'CreateCreature("RA#SMUB1",[3310.1215]' 'CreateCreature("RA#SMUB2",[3345.1200]' 'CreateCreature("RA#SMUB3",[3335.1240]' 'CreateCreature("RA#SMUB4",[3300.1270]' \
    || { echo "check: AR0300.BCS: the tier-1 smuggler block (RA#PoF 2, night, chapter $Q_CH6 on, four smugglers, RA#PoFTier 1, RA#PoF 3) is wrong"; FAILED=1; }
  # Every block that creates a smuggler has the value guard, !Exists and the pause; none creates one twice.
  all=$($BLKQ count "$B" 'CreateCreature("RA#SM')
  guarded=$($BLKQ count "$B" 'CreateCreature("RA#SM' 'Global("RA#PoF","GLOBAL",2)' '!Exists("RA#SM' '!Dead("RA#SM' "$PAUSE1" "$PAUSE2")
  [ "$all" = 2 ] && [ "$guarded" = 2 ] || { echo "check: AR0300.BCS: a smuggler spawn block has no RA#PoF 2 / !Exists / !Dead / pause guard ($guarded of $all)"; FAILED=1; }
  [ "$(/usr/bin/grep -c 'CreateCreature("RA#SMUG' "$B")" = 3 ] && [ "$(/usr/bin/grep -c 'CreateCreature("RA#SMUB' "$B")" = 4 ] \
    || { echo "check: AR0300.BCS: expected three tier-0 and four tier-1 smugglers"; FAILED=1; }
  # The map note, once.
  $BLKQ any "$B" 'GlobalGT("RA#PoF","GLOBAL",1)' 'Global("RA#PoFWareNote","GLOBAL",0)' 'SetGlobal("RA#PoFWareNote","GLOBAL",1)' 'AddMapNoteColor([3358.1089]' "$PAUSE1" "$PAUSE2" \
    || { echo "check: AR0300.BCS has no once-only map note block for the warehouse door"; FAILED=1; }
fi

# The smugglers: tier 0 and tier 1 differ in level and HP; the ledger is on the first of each, droppable.
python3 -I - "$OV" <<'PYEOF' || { echo "check: the smuggler creatures are wrong (see above)"; FAILED=1; }
import struct, sys, os
ov = sys.argv[1]
def cre(stem):
    return open(os.path.join(ov, stem + ".CRE"), "rb").read()
def items(d):
    slots, = struct.unpack_from("<I", d, 0x2b8)
    base, = struct.unpack_from("<I", d, 0x2bc)
    out = []
    for s in range(40):
        idx, = struct.unpack_from("<H", d, slots + s * 2)
        if idx == 0xffff:
            continue
        o = base + idx * 0x14
        res = d[o:o + 8].split(b"\0", 1)[0].decode("ascii").upper()
        flags, = struct.unpack_from("<I", d, o + 0x10)
        out.append((res, flags))
    return out
bad = []
pairs = [("RA#SMUG1", "RA#SMUB1"), ("RA#SMUG2", "RA#SMUB2"), ("RA#SMUG3", "RA#SMUB3")]
for a, b in pairs:
    da, db = cre(a), cre(b)
    la, lb = da[0x234], db[0x234]
    ha, hb = struct.unpack_from("<H", da, 0x26)[0], struct.unpack_from("<H", db, 0x26)[0]
    if lb != la + 4: bad.append("%s level %d is not %s level %d + 4" % (b, lb, a, la))
    if hb != ha * 5 // 4: bad.append("%s HP %d is not %s HP %d + 25%%" % (b, hb, a, ha))
    if not 7 <= la <= 9: bad.append("%s level %d is outside 7-9" % (a, la))
for stem in ["RA#SMUG1", "RA#SMUG2", "RA#SMUG3", "RA#SMUB1", "RA#SMUB2", "RA#SMUB3", "RA#SMUB4"]:
    d = cre(stem)
    sn = d[0x280:0x2a0].split(b"\0", 1)[0].decode("ascii")
    if sn != stem: bad.append("%s script name is %s" % (stem, sn))
    if d[0x2cc:0x2d4].split(b"\0", 1)[0] != b"RA#SMUG": bad.append("%s dialogue is not RA#SMUG" % stem)
    if d[0x248:0x250].split(b"\0", 1)[0] != b"RA#SMUG": bad.append("%s script is not RA#SMUG" % stem)
    if d[0x270] != 128: bad.append("%s is not neutral at the start" % stem)
    for res, flags in items(d):
        if res == "RA#LEDGR" and flags & 0x8:
            bad.append("%s holds RA#LEDGR undroppable" % stem)
    has_ledger = any(r == "RA#LEDGR" for r, f in items(d))
    if has_ledger != (stem in ("RA#SMUG1", "RA#SMUB1")):
        bad.append("%s: the ledger is on the wrong creature" % stem)
# The mage: three wizard spells known and memorized.
d = cre("RA#SMUB4")
ko, kc = struct.unpack_from("<II", d, 0x2a0)
known = sorted(d[ko + i * 12:ko + i * 12 + 8].split(b"\0", 1)[0].decode("ascii") for i in range(kc))
if known != ["SPWI112", "SPWI213", "SPWI215"]: bad.append("RA#SMUB4 knows %s" % known)
mo, mc = struct.unpack_from("<II", d, 0x2b0)
mem = sorted(d[mo + i * 12:mo + i * 12 + 8].split(b"\0", 1)[0].decode("ascii") for i in range(mc))
if mem != ["SPWI112"] * 4 + ["SPWI213"] * 2 + ["SPWI215"] * 2: bad.append("RA#SMUB4 memorizes %s" % mem)
for line in bad: print("  " + line)
sys.exit(1 if bad else 0)
PYEOF
python3 -I - "$OV/RA#LEDGR.ITM" <<'PYEOF' || { echo "check: RA#LEDGR.ITM is critical or not movable"; FAILED=1; }
import struct, sys
d = open(sys.argv[1], "rb").read()
flags, = struct.unpack_from("<I", d, 0x18)
sys.exit(0 if flags & 0x1 == 0 and flags & 0x4 else 1)
PYEOF

# Their dialogue: one exchange, both replies end the talk with Enemy() and RA#PoFFight 1.
if decomp RA#SMUG.DLG; then
  S="$WORK/out/RA#SMUG.d"
  $REACH "$S" 'Global\("RA#PoFFight","GLOBAL",0\)' 'SetGlobal("RA#PoFFight","GLOBAL",1)' \
    || { echo "check: RA#SMUG.DLG: the talk does not reach RA#PoFFight 1"; FAILED=1; }
  $REACH "$S" 'Global\("RA#PoFFight","GLOBAL",0\)' 'Enemy()' \
    || { echo "check: RA#SMUG.DLG: the talk does not end in Enemy()"; FAILED=1; }
  [ "$(/usr/bin/grep -c 'Enemy()' "$S")" = 2 ] || { echo "check: RA#SMUG.DLG: both replies must end in Enemy()"; FAILED=1; }
fi
# Their script: the carrier starts the talk; they turn hostile together; the mage casts.
if decomp RA#SMUG.BCS; then
  B="$WORK/out/RA#SMUG.baf"
  $BLKQ any "$B" 'Name("RA#SMUG1",Myself)' 'Name("RA#SMUB1",Myself)' 'Global("RA#PoFFight","GLOBAL",0)' 'StartDialogNoSet([PC])' 'RealGlobalTimerExpired("RA#PoFSmugT","GLOBAL")' \
    || { echo "check: RA#SMUG.BCS: the carrier does not start the talk"; FAILED=1; }
  $BLKQ any "$B" 'Global("RA#PoFFight","GLOBAL",1)' '!Allegiance(Myself,ENEMY)' 'ChangeEnemyAlly(Myself,ENEMY)' \
    || { echo "check: RA#SMUG.BCS: the smugglers do not turn hostile when the fight begins"; FAILED=1; }
  $BLKQ any "$B" 'Dead("RA#SMUG1")' 'Dead("RA#SMUB1")' 'SetGlobal("RA#PoFFight","GLOBAL",1)' \
    || { echo "check: RA#SMUG.BCS: no fight when the speaker dies first"; FAILED=1; }
  for sp in SPWI215 SPWI213 SPWI112; do
    $BLKQ any "$B" "HaveSpellRES(\"$sp\")" "SpellRES(\"$sp\",NearestEnemyOf(Myself))" \
      || { echo "check: RA#SMUG.BCS: the mage never casts $sp"; FAILED=1; }
  done
  $BLKQ any "$B" 'AttackReevaluate(NearestEnemyOf(Myself),30)' || { echo "check: RA#SMUG.BCS: nobody attacks"; FAILED=1; }
fi

# Roderick: the day-time remark once, and the reading of the ledger.
if decomp RA#ROD.BCS; then
  B="$WORK/out/RA#ROD.baf"
  $BLKQ any "$B" 'InParty("RA#ROD")' 'Global("RA#PoF","GLOBAL",2)' 'Global("RA#PoFDay","GLOBAL",0)' 'AreaCheck("AR0300")' '!TimeOfDay(NIGHT)' 'StartDialogNoSet(Player1)' "$PAUSE1" "$PAUSE2" \
    || { echo "check: RA#ROD.BCS has no day-time remark block (RA#PoF 2, RA#PoFDay 0, AR0300, not night)"; FAILED=1; }
  $BLKQ any "$B" 'InParty("RA#ROD")' 'Global("RA#PoF","GLOBAL",3)' 'PartyHasItem("RA#LEDGR")' 'StartDialogNoSet(Player1)' '!ActuallyInCombat()' "$PAUSE1" "$PAUSE2" \
    || { echo "check: RA#ROD.BCS has no ledger block (RA#PoF 3, PartyHasItem RA#LEDGR)"; FAILED=1; }
fi
if decomp RA#RODJ.DLG; then
  J="$WORK/out/RA#RODJ.d"
  $REACH "$J" 'Global\("RA#PoF","GLOBAL",2\)Global\("RA#PoFDay","GLOBAL",0\)' 'SetGlobal("RA#PoFDay","GLOBAL",1)' \
    || { echo "check: RA#RODJ.DLG: the day-time remark does not set RA#PoFDay 1"; FAILED=1; }
  $REACH "$J" 'Global\("RA#PoF","GLOBAL",3\)PartyHasItem\("RA#LEDGR"\)' 'SetGlobal("RA#PoF","GLOBAL",4)' \
    || { echo "check: RA#RODJ.DLG: the ledger talk does not reach RA#PoF 4"; FAILED=1; }
  /usr/bin/grep -qF 'AreaCheck("AR0300")' "$J" || { echo "check: RA#RODJ.d: the day-time remark is not tied to AR0300"; FAILED=1; }
fi
# The step 3 journal entry is added when the ledger is read and names the Docks and the Slums; the map note names the door.
/usr/bin/grep -qF 'UNSOLVED_JOURNAL @5290' "$REPO_DIR/RA_Roderick/bg2/quest/rod_quest.d" || { echo "check: rod_quest.d does not add the step 3 journal entry @5290"; FAILED=1; }
qtext() { awk -v n="$1" '$1 == "@" n {f = 1} f {print} f && /~[[:space:]]*$/ && !/^@[0-9]+ = ~[^~]*$/ {exit}' "$REPO_DIR/RA_Roderick/tra/english/quest.tra"; }
qtext 5290 | /usr/bin/grep -q 'Docks' || { echo "check: the step 3 journal entry @5290 does not name the Docks"; FAILED=1; }
qtext 5290 | /usr/bin/grep -q 'Slums' || { echo "check: the step 3 journal entry @5290 does not name the Slums"; FAILED=1; }
qtext 5295 | /usr/bin/grep -q 'warehouse' || { echo "check: the map note @5295 does not name the warehouse"; FAILED=1; }

# ----------------------------------------------------------------------------
# Quest step 4: Tomas in the Temple of Ilmater (AR0408) and the confession.
# ----------------------------------------------------------------------------
FLOW="python3 -I $REPO_DIR/tools/tests/dlg_flow.py"
if decomp AR0408.BCS; then
  B="$WORK/out/AR0408.baf"
  [ "$($BLKQ count "$B" 'CreateCreature("RA#TOMAS",')" = 1 ] || { echo "check: AR0408.BCS must create RA#TOMAS in exactly one block"; FAILED=1; }
  $BLKQ any "$B" 'GlobalGT("RA#PoF","GLOBAL",3)' 'GlobalLT("RA#PoF","GLOBAL",8)' 'InParty("RA#ROD")' '!Exists("RA#TOMAS")' '!Dead("RA#TOMAS")' \
      "CreateCreature(\"RA#TOMAS\",$(pt tomas),NWW)" "$PAUSE1" "$PAUSE2" \
    || { echo "check: AR0408.BCS: the Tomas block needs RA#PoF 4-7, !Exists, !Dead, Roderick in the party, the pause guards and the config point of lib/config.tpa"; FAILED=1; }
fi
# Tomas himself: creature, dialogue, script.
python3 -I "$REPO_DIR/tools/tests/cre.py" "$OV/RA#TOMAS.CRE" script_name=RA#TOMAS dialog=RA#TOMAS override_script=RA#TOMAS default_script= ea=128 general=1 \
  || { echo "check: RA#TOMAS.CRE fields wrong"; FAILED=1; }
if decomp RA#TOMAS.BCS; then
  B="$WORK/out/RA#TOMAS.baf"
  for step in 4 7; do
    $BLKQ any "$B" "Global(\"RA#PoF\",\"GLOBAL\",$step)" 'IsValidForPartyDialogue("RA#ROD")' 'Range([PC],18)' 'StartDialogNoSet([PC])' 'RealGlobalTimerExpired("RA#PoFTomasT","GLOBAL")' "$PAUSE1" "$PAUSE2" \
      || { echo "check: RA#TOMAS.BCS does not start the talk at RA#PoF $step with Roderick valid for the talk, in range 18 and not paused"; FAILED=1; }
  done
fi
# The talk: no talk without Roderick; the first meeting is paused in chapters 4 and 5; the
# three replies set the trust (support 2, silence 1, rebuke 0) and each reaches RA#PoF 5 and the journal.
if decomp RA#TOMAS.DLG && decomp RA#RODJ.DLG; then
  T="$WORK/out/RA#TOMAS.d"
  J="$WORK/out/RA#RODJ.d"
  /usr/bin/grep -qE '^(IF (WEIGHT #[0-9]+ )?)?~[[:space:]]*!InParty\("RA#ROD"\)' "$T" || { echo "check: RA#TOMAS.d has no state for a party without Roderick"; FAILED=1; }
  $FLOW --from '^Global\("RA#PoF","GLOBAL",4\)IsValidForPartyDialogue\("RA#ROD"\)!Global\("CHAPTER","GLOBAL",'$Q_CH4'\)!Global\("CHAPTER","GLOBAL",'$Q_CH5'\)$' 'SetGlobal("RA#PoF","GLOBAL",5)' "$T" "$J" \
    || { echo "check: RA#TOMAS.d: the first meeting (RA#PoF 4, Roderick in the party, paused in chapters 4 and 5) does not reach RA#PoF 5"; FAILED=1; }
  for n in 2 1 0; do
    $FLOW 1 'SetGlobal("RA#PoFTrust","GLOBAL",'$n')' 'SetGlobal("RA#PoF","GLOBAL",5)' "$T" "$J" \
      || { echo "check: RA#TOMAS.d: the reply that sets RA#PoFTrust $n is missing, or does not reach RA#PoF 5"; FAILED=1; }
  done
  [ "$(/usr/bin/grep -c 'SetGlobal("RA#PoF","GLOBAL",5)' "$T")" = 1 ] && [ "$(/usr/bin/grep -c 'UNSOLVED_JOURNAL' "$T")" = 1 ] \
    || { echo "check: RA#TOMAS.d: exactly one transition must set RA#PoF 5 and open the journal entry"; FAILED=1; }
  # Roderick speaks in the talk: the interjections are RA#RODJ's.
  [ "$(/usr/bin/grep -c 'EXTERN ~RA#RODJ~' "$T")" -ge 7 ] || { echo "check: RA#TOMAS.d has too few Roderick interjections (EXTERN RA#RODJ)"; FAILED=1; }
fi
# Tomas killed before the talk: Roderick's script moves the quest on to RA#PoF 5.
if decomp RA#ROD.BCS; then
  B="$WORK/out/RA#ROD.baf"
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#PoF","GLOBAL",4)' 'Dead("RA#TOMAS")' 'SetGlobal("RA#PoF","GLOBAL",5)' 'AddJournalEntry(' "$PAUSE1" "$PAUSE2" \
    || { echo "check: RA#ROD.BCS has no block that sets RA#PoF 5 when Tomas is dead at RA#PoF 4"; FAILED=1; }
fi
# The journal entries name the Temple of Ilmater, the Slums and the house in the Bridge District.
/usr/bin/grep -qF 'UNSOLVED_JOURNAL @5390' "$REPO_DIR/RA_Roderick/bg2/quest/tomas.d" || { echo "check: tomas.d does not add the step 4 journal entry @5390"; FAILED=1; }
for n in 5390 5391; do
  qtext $n | /usr/bin/grep -q 'Temple of Ilmater' || { echo "check: the step 4 journal entry @$n does not name the Temple of Ilmater"; FAILED=1; }
  qtext $n | /usr/bin/grep -q 'Slums' || { echo "check: the step 4 journal entry @$n does not name the Slums"; FAILED=1; }
  qtext $n | /usr/bin/grep -q 'Bridge District' || { echo "check: the step 4 journal entry @$n does not name the Bridge District"; FAILED=1; }
done

# ----------------------------------------------------------------------------
# Quest step 5: Vandermere's house (AR0527 ground floor, AR0528 cellar) and the four choices.
# The coordinates are the ones in lib/config.tpa (ra_q_*): read from there, not repeated here.
# ----------------------------------------------------------------------------
# AR0500: a once-only map note on the door of the house.
if decomp AR0500.BCS; then
  $BLKQ any "$WORK/out/AR0500.baf" 'GlobalGT("RA#PoF","GLOBAL",4)' 'Global("RA#PoFHouseNote","GLOBAL",0)' 'InParty("RA#ROD")' 'SetGlobal("RA#PoFHouseNote","GLOBAL",1)' \
      "AddMapNoteColor([$(cfg ra_q_house_note_x).$(cfg ra_q_house_note_y)]" "$PAUSE1" "$PAUSE2" \
    || { echo "check: AR0500.BCS has no once-only map note block for Vandermere's house"; FAILED=1; }
fi
# The ARE headers of both house areas name their (new) scripts; AR0528 holds no gold (Ruling 8: the gold is paid by script).
(cd "$WORK" && "$WEIDU" --game . --out out --biff-get AR0528.ARE) >"$WORK/biff2.log" 2>&1
[ -s "$WORK/out/AR0528.ARE" ] || { echo "check: could not extract the vanilla AR0528.ARE"; FAILED=1; }
python3 -I - "$OV" "$WORK/out/AR0528.ARE" <<'PYEOFB' || { echo "check: the house areas are wrong (see above)"; FAILED=1; }
import struct, sys, os
ov, vanilla = sys.argv[1], sys.argv[2]
bad = []
for a in ("AR0527", "AR0528"):
    d = open(os.path.join(ov, a + ".ARE"), "rb").read()
    name = d[0x94:0x9c].split(b"\0", 1)[0].decode()
    if name != a:
        bad.append("%s.ARE header names the script %r, expected %r" % (a, name, a))
    if not os.path.exists(os.path.join(ov, a + ".BCS")):
        bad.append("%s.BCS is missing" % a)
def gold(path):
    d = open(path, "rb").read()
    items = struct.unpack_from("<I", d, 0x78)[0]
    n = struct.unpack_from("<H", d, 0x76)[0]
    return sorted((i, struct.unpack_from("<H", d, items + i * 0x14 + 0x0a)[0]) for i in range(n)
                  if d[items + i * 0x14:items + i * 0x14 + 8].split(b"\0", 1)[0].decode().upper() == "MISC07")
if gold(os.path.join(ov, "AR0528.ARE")) != gold(vanilla):
    bad.append("AR0528.ARE gold (MISC07) differs from the game's own: the quest adds none (Ruling 8)")
for b in bad:
    print(b)
sys.exit(1 if bad else 0)
PYEOFB
# AR0527: the ground floor. Both tiers; the chapter decides, and each sets RA#PoFTier.
if decomp AR0527.BCS; then
  B="$WORK/out/AR0527.baf"
  VFN=W; [ "$(cfg ra_q_house_face)" = 4 ] || { echo "check: ra_q_house_face is not 4 (W): update the check"; FAILED=1; }
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",5)' 'Global("RA#PoFHouse","GLOBAL",0)' 'InParty("RA#ROD")' "GlobalLT(\"CHAPTER\",\"GLOBAL\",$Q_CH6)" \
      '!Exists("RA#VGRD1")' '!Dead("RA#VGRD1")' '!Exists("RA#VGRD2")' '!Dead("RA#VGRD2")' '!Exists("RA#VMAGE")' '!Dead("RA#VMAGE")' "$PAUSE1" "$PAUSE2" \
      'SetGlobal("RA#PoFTier","GLOBAL",0)' "CreateCreature(\"RA#VGRD1\",$(pt vgrd1),$VFN)" "CreateCreature(\"RA#VGRD2\",$(pt vgrd2),$VFN)" "CreateCreature(\"RA#VMAGE\",$(pt vmage),$VFN)" \
    || { echo "check: AR0527.BCS: the tier-0 block (RA#PoF 5, chapter below $Q_CH6, two guards and the mage, RA#PoFTier 0) is wrong"; FAILED=1; }
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",5)' 'Global("RA#PoFHouse","GLOBAL",0)' 'InParty("RA#ROD")' "GlobalGT(\"CHAPTER\",\"GLOBAL\",$Q_CH6M)" \
      '!Exists("RA#VGRB1")' '!Dead("RA#VGRB1")' '!Exists("RA#VGRB2")' '!Dead("RA#VGRB2")' '!Exists("RA#VGRB3")' '!Dead("RA#VGRB3")' '!Exists("RA#VMAGB")' '!Dead("RA#VMAGB")' "$PAUSE1" "$PAUSE2" \
      'SetGlobal("RA#PoFTier","GLOBAL",1)' "CreateCreature(\"RA#VGRB1\",$(pt vgrd1),$VFN)" "CreateCreature(\"RA#VGRB2\",$(pt vgrd2),$VFN)" "CreateCreature(\"RA#VGRB3\",$(pt vgrd3),$VFN)" "CreateCreature(\"RA#VMAGB\",$(pt vmage),$VFN)" \
    || { echo "check: AR0527.BCS: the tier-1 block (RA#PoF 5, chapter $Q_CH6 on, three guards and the mage, RA#PoFTier 1) is wrong"; FAILED=1; }
  # Every block that creates one has the value guard, !Exists, !Dead and the pause; no block creates a creature twice.
  all=$($BLKQ count "$B" 'CreateCreature("RA#V')
  guarded=$($BLKQ count "$B" 'CreateCreature("RA#V' 'Global("RA#PoF","GLOBAL",5)' 'Global("RA#PoFHouse","GLOBAL",0)' '!Exists("RA#V' '!Dead("RA#V' "$PAUSE1" "$PAUSE2")
  [ "$all" = 2 ] && [ "$guarded" = 2 ] || { echo "check: AR0527.BCS: a creation block has no RA#PoF 5 / RA#PoFHouse / !Exists / !Dead / pause guard ($guarded of $all)"; FAILED=1; }
  [ "$(/usr/bin/grep -c 'CreateCreature("RA#VGRD' "$B")" = 2 ] && [ "$(/usr/bin/grep -c 'CreateCreature("RA#VGRB' "$B")" = 3 ] && [ "$(/usr/bin/grep -c 'CreateCreature("RA#VMAG' "$B")" = 2 ] \
    || { echo "check: AR0527.BCS: expected two tier-0 and three tier-1 guards, and one mage for each tier"; FAILED=1; }
fi
# AR0528: Vandermere and the three captives, and the captives' release (rescue first; or the talk is over and he is gone or dead).
if decomp AR0528.BCS; then
  B="$WORK/out/AR0528.baf"
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",5)' 'Global("RA#PoFCellar","GLOBAL",0)' 'InParty("RA#ROD")' "$PAUSE1" "$PAUSE2" \
      '!Exists("RA#VANDR")' '!Dead("RA#VANDR")' '!Exists("RA#CAPT1")' '!Dead("RA#CAPT3")' \
      "CreateCreature(\"RA#VANDR\",$(pt vandr),W)" "CreateCreature(\"RA#CAPT1\",$(pt capt1),S)" "CreateCreature(\"RA#CAPT2\",$(pt capt2),S)" "CreateCreature(\"RA#CAPT3\",$(pt capt3),S)" \
    || { echo "check: AR0528.BCS: the block that creates Vandermere and the captives at RA#PoF 5 is wrong"; FAILED=1; }
  [ "$($BLKQ count "$B" 'CreateCreature(')" = 1 ] || { echo "check: AR0528.BCS must create the cellar's creatures in exactly one block"; FAILED=1; }
  $BLKQ any "$B" 'Global("RA#PoFFreed","GLOBAL",1)' 'Global("RA#PoFCaptOut","GLOBAL",0)' 'SetGlobal("RA#PoFCaptOut","GLOBAL",1)' 'ActionOverride("RA#CAPT1",EscapeAreaDestroy(' 'ActionOverride("RA#CAPT3",EscapeAreaDestroy(' \
    || { echo "check: AR0528.BCS: no block frees the captives when the rescue reply is chosen (RA#PoFFreed 1)"; FAILED=1; }
  $BLKQ any "$B" 'GlobalGT("RA#PoF","GLOBAL",5)' 'Global("RA#PoFCaptOut","GLOBAL",0)' 'OR(3)' '!Exists("RA#VANDR")' 'Dead("RA#VANDR")' 'Global("RA#PoFJustice","GLOBAL",1)' 'SetGlobal("RA#PoFCaptOut","GLOBAL",1)' 'ActionOverride("RA#CAPT2",EscapeAreaDestroy(' \
    || { echo "check: AR0528.BCS: no block frees the captives once Vandermere is gone or dead (RA#PoF 6 or later)"; FAILED=1; }
fi
# The creatures: fields, and tier 1 is four levels up and a quarter more HP than the tier-0 stem it follows.
chk_cre() { # STEM FIELD=VALUE...
  stem=$1; shift
  python3 -I "$REPO_DIR/tools/tests/cre.py" "$OV/$stem.CRE" "$@" >/dev/null || { echo "check: $stem.CRE fields wrong"; FAILED=1; }
}
chk_cre RA#VANDR script_name=RA#VANDR dialog=RA#VANDR override_script=RA#VANDR default_script= ea=128 general=1 level=8 class=4
chk_cre RA#CAPT1 script_name=RA#CAPT1 dialog= ea=128 level=1 hp_max=4
chk_cre RA#CAPT2 script_name=RA#CAPT2 dialog= ea=128 level=1 hp_max=4
chk_cre RA#CAPT3 script_name=RA#CAPT3 dialog= ea=128 level=1 hp_max=4
chk_cre RA#VGRD1 script_name=RA#VGRD1 override_script=RA#VGRD ea=255 level=9 class=2 hp_max=68 xp=250000
chk_cre RA#VGRD2 script_name=RA#VGRD2 override_script=RA#VGRD ea=255 level=8 class=2 hp_max=53 xp=125000
chk_cre RA#VMAGE script_name=RA#VMAGE override_script=RA#VGRD ea=255 level=9 class=1 hp_max=20 xp=135000
chk_cre RA#VGRB1 script_name=RA#VGRB1 override_script=RA#VGRD ea=255 level=13 class=2 hp_max=85 xp=1250000
chk_cre RA#VGRB2 script_name=RA#VGRB2 override_script=RA#VGRD ea=255 level=12 class=2 hp_max=66 xp=1000000
chk_cre RA#VGRB3 script_name=RA#VGRB3 override_script=RA#VGRD ea=255 level=12 class=2 hp_max=66 xp=1000000
chk_cre RA#VMAGB script_name=RA#VMAGB override_script=RA#VGRD ea=255 level=13 class=1 hp_max=25 xp=1125000
python3 -I - "$OV" <<'PYEOFC' || { echo "check: the house's creatures are wrong (see above)"; FAILED=1; }
import struct, sys, os
ov = sys.argv[1]
def cre(stem):
    return open(os.path.join(ov, stem + ".CRE"), "rb").read()
bad = []
for a, b in [("RA#VGRD1", "RA#VGRB1"), ("RA#VGRD2", "RA#VGRB2"), ("RA#VMAGE", "RA#VMAGB")]:
    da, db = cre(a), cre(b)
    la, lb = da[0x234], db[0x234]
    ha, hb = struct.unpack_from("<H", da, 0x26)[0], struct.unpack_from("<H", db, 0x26)[0]
    if lb != la + 4:
        bad.append("%s is level %d, %s level %d: expected four more" % (a, la, b, lb))
    if hb != (ha * 5) // 4:
        bad.append("%s has %d HP, %s has %d: expected %d (a quarter more)" % (a, ha, b, hb, (ha * 5) // 4))
    if da[0x248:0x250] != db[0x248:0x250]:
        bad.append("%s and %s have different scripts" % (a, b))
for stem in ("RA#VMAGE", "RA#VMAGB"):
    if b"SPWI312" not in cre(stem):
        bad.append("%s knows no Slow" % stem)
if b"SPWI401" in cre("RA#VMAGE") or b"SPWI401" not in cre("RA#VMAGB"):
    bad.append("only the tier-1 mage casts Confusion")
for b in bad:
    print(b)
sys.exit(1 if bad else 0)
PYEOFC
# Vandermere's script: starts the talk at RA#PoF 5 only, with Roderick in the party; turns on a party that hits him.
if decomp RA#VANDR.BCS; then
  B="$WORK/out/RA#VANDR.baf"
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",5)' 'IsValidForPartyDialogue("RA#ROD")' 'StartDialogNoSet([PC])' 'RealGlobalTimerExpired("RA#PoFVandT","GLOBAL")' "$PAUSE1" "$PAUSE2" \
    || { echo "check: RA#VANDR.BCS does not start the talk only at RA#PoF 5 with Roderick valid for party dialogue"; FAILED=1; }
  ! /usr/bin/grep -q 'InParty' "$B" || { echo "check: RA#VANDR.BCS tests InParty: his talk CHAINs Roderick's lines, so it must be IsValidForPartyDialogue"; FAILED=1; }
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",5)' 'AttackedBy([PC],DEFAULT)' 'ChangeEnemyAlly(Myself,ENEMY)' \
    || { echo "check: RA#VANDR.BCS: a blow before the talk does not turn him hostile"; FAILED=1; }
fi
decomp RA#VGRD.BCS || true
# The talk: no talk without Roderick; the first meeting is paused in chapters 4 and 5; four replies;
# rescue first, justice (needs the ledger), vengeance, the bribe; every branch reaches RA#PoF 6 and the journal.
if decomp RA#VANDR.DLG && decomp RA#RODJ.DLG; then
  T="$WORK/out/RA#VANDR.d"
  J="$WORK/out/RA#RODJ.d"
  EXC="python3 -I $REPO_DIR/tools/tests/dlg_exclude.py"
  /usr/bin/grep -q '^IF ~[[:space:]]*!IsValidForPartyDialogue("RA#ROD")' "$T" || { echo "check: RA#VANDR.d has no state for a party without Roderick"; FAILED=1; }
  [ "$(/usr/bin/grep -cE 'THEN REPLY #[0-9]+ /\* ~(Open those cells first|This ledger carries|You sold Marianne|Fifteen hundred\. Hand)' "$T")" -ge 4 ] \
    || { echo "check: RA#VANDR.d: the first choice does not offer the four replies (rescue, justice, vengeance, bribe)"; FAILED=1; }
  $FLOW --from '^Global\("RA#PoF","GLOBAL",5\)!Global\("RA#PoFFreed","GLOBAL",1\)IsValidForPartyDialogue\("RA#ROD"\)!Global\("CHAPTER","GLOBAL",'$Q_CH4'\)!Global\("CHAPTER","GLOBAL",'$Q_CH5'\)$' 'SetGlobal("RA#PoF","GLOBAL",6)' "$T" "$J" \
    || { echo "check: RA#VANDR.d: the first meeting (RA#PoF 5, Roderick in the party, paused in chapters 4 and 5) does not reach RA#PoF 6"; FAILED=1; }
  # The reply that offers justice needs the ledger.
  /usr/bin/grep -qE 'PartyHasItem\("RA#LEDGR"\)' "$T" && awk '/PartyHasItem\("RA#LEDGR"\)/ {getline x; if (x ~ /This ledger carries/) f = 1} END {exit !f}' "$T" \
    || { echo "check: RA#VANDR.d: the justice reply is not tied to PartyHasItem(\"RA#LEDGR\")"; FAILED=1; }
  # Each outcome is set once, and its branch reaches RA#PoF 6.
  for o in Redemption Justice Vengeance; do
    $FLOW 1 'SetGlobal("RA#PoF'$o'","GLOBAL",1)' 'SetGlobal("RA#PoF","GLOBAL",6)' "$T" "$J" \
      || { echo "check: RA#VANDR.d: the transition that sets RA#PoF$o is missing, or does not reach RA#PoF 6"; FAILED=1; }
  done
  /usr/bin/grep -q 'GiveGold' "$T" && { echo "check: RA#VANDR.d pays gold: the bribe pays nothing"; FAILED=1; }
  $FLOW 1 'SetGlobal("RA#PoFBribed","GLOBAL",1)' 'SetGlobal("RA#PoF","GLOBAL",6)' "$T" "$J" \
    || { echo "check: RA#VANDR.d: the bribe (insist) reply is missing or does not reach RA#PoF 6"; FAILED=1; }
  # Justice and vengeance exclude each other; the bribe sets no outcome; every path to RA#PoF 6 opens the journal.
  $EXC 'SetGlobal("RA#PoFJustice","GLOBAL",1)' 'RA#PoFVengeance' "$T" "$J" || { echo "check: RA#VANDR.d: a path sets RA#PoFJustice and then RA#PoFVengeance"; FAILED=1; }
  $EXC 'SetGlobal("RA#PoFVengeance","GLOBAL",1)' 'RA#PoFJustice' "$T" "$J" || { echo "check: RA#VANDR.d: a path sets RA#PoFVengeance and then RA#PoFJustice"; FAILED=1; }
  for o in Redemption Justice Vengeance; do
    $EXC 'SetGlobal("RA#PoFBribed","GLOBAL",1)' "RA#PoF$o" "$T" "$J" || { echo "check: RA#VANDR.d: the bribe branch sets RA#PoF$o"; FAILED=1; }
  done
  # RA#PoFRedemption only comes with the rescue reply (which frees the captives at once).
  [ "$(/usr/bin/grep -c 'RA#PoFRedemption' "$T")" = 1 ] && [ "$(/usr/bin/grep -c 'SetGlobal("RA#PoFFreed","GLOBAL",1)' "$T")" = 1 ] \
    || { echo "check: RA#VANDR.d: RA#PoFRedemption and RA#PoFFreed must be set once, by the rescue reply"; FAILED=1; }
  [ "$(/usr/bin/grep -c 'SetGlobal("RA#PoF","GLOBAL",6)' "$T")" = 4 ] && [ "$(/usr/bin/grep -c 'UNSOLVED_JOURNAL' "$T")" = 4 ] \
    || { echo "check: RA#VANDR.d: exactly four transitions (justice, vengeance, fight, bribe) must set RA#PoF 6, each with a journal entry"; FAILED=1; }
  # Justice moves him away; vengeance kills him by script (Kill()); the fights make him an enemy.
  /usr/bin/grep -q 'EscapeAreaDestroy' "$T" || { echo "check: RA#VANDR.d: the justice branch does not move Vandermere away (EscapeAreaDestroy)"; FAILED=1; }
  /usr/bin/grep -q 'Kill("RA#VANDR")' "$T" || { echo "check: RA#VANDR.d: the vengeance branch does not kill Vandermere with Kill()"; FAILED=1; }
  $FLOW 1 'SetGlobal("RA#PoFVengeance","GLOBAL",1)' 'Kill("RA#VANDR")' "$T" "$J" || { echo "check: RA#VANDR.d: the vengeance transition does not reach Kill()"; FAILED=1; }
  [ "$(/usr/bin/grep -c 'Enemy()' "$T")" = 2 ] || { echo "check: RA#VANDR.d: the two fight branches (the fight after the rescue and the bribe) must turn him hostile"; FAILED=1; }
  # Roderick speaks in the talk: the interjections are RA#RODJ's.
  [ "$(/usr/bin/grep -c 'EXTERN ~RA#RODJ~' "$T")" -ge 5 ] || { echo "check: RA#VANDR.d has too few Roderick interjections (EXTERN RA#RODJ)"; FAILED=1; }
fi
# Roderick's script: Vandermere dead before the talk moves the quest on without a flag; vengeance
# keeps him on the target and gives him one line afterwards; RA#PoF 7 follows the captives' release.
if decomp RA#ROD.BCS; then
  B="$WORK/out/RA#ROD.baf"
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#PoF","GLOBAL",5)' 'Dead("RA#VANDR")' 'SetGlobal("RA#PoF","GLOBAL",6)' 'AddJournalEntry(' "$PAUSE1" "$PAUSE2" \
    || { echo "check: RA#ROD.BCS has no block that sets RA#PoF 6 when Vandermere is dead at RA#PoF 5"; FAILED=1; }
  if $BLKQ any "$B" 'Dead("RA#VANDR")' 'SetGlobal("RA#PoFJustice"' || $BLKQ any "$B" 'Dead("RA#VANDR")' 'SetGlobal("RA#PoFVengeance"' || $BLKQ any "$B" 'Dead("RA#VANDR")' 'SetGlobal("RA#PoFRedemption"'; then
    echo "check: RA#ROD.BCS sets an outcome flag when Vandermere dies"; FAILED=1
  fi
  ! /usr/bin/grep -q 'Attack("RA#VANDR")' "$B" || { echo "check: RA#ROD.BCS still has an Attack block against Vandermere"; FAILED=1; }
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#PoFVengeance","GLOBAL",1)' 'Global("RA#PoFVengLine","GLOBAL",0)' 'Dead("RA#VANDR")' 'SetGlobal("RA#PoFVengLine","GLOBAL",1)' 'DisplayStringHead(Myself,' \
    || { echo "check: RA#ROD.BCS has no once-only line for Roderick after the killing"; FAILED=1; }
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#PoF","GLOBAL",6)' 'Global("RA#PoFCaptOut","GLOBAL",1)' 'SetGlobal("RA#PoF","GLOBAL",7)' 'GiveGoldForce(2500)' 'AddJournalEntry(' 'OR(3)' 'Dead("RA#VANDR")' '!Exists("RA#VANDR")' 'Global("RA#PoFVengeance","GLOBAL",1)' "$PAUSE1" "$PAUSE2" \
    || { echo "check: RA#ROD.BCS has no block that sets RA#PoF 7 (and pays 2500 gold) once the captives are free and Vandermere is dead, gone or killed by vengeance"; FAILED=1; }
  # The reward gold is paid in exactly one place, by script, in the block that moves RA#PoF 6 to 7 (every path goes through it).
  [ "$($BLKQ count "$B" 'GiveGoldForce(')" = 1 ] && [ "$($BLKQ count "$B" 'GiveGoldForce(2500)' 'Global("RA#PoF","GLOBAL",6)' 'SetGlobal("RA#PoF","GLOBAL",7)')" = 1 ] \
    || { echo "check: RA#ROD.BCS must pay GiveGoldForce(2500) exactly once, in the RA#PoF 6 to 7 block"; FAILED=1; }
  ! /usr/bin/grep -rqE 'GiveGold|MISC07' "$REPO_DIR"/RA_Roderick/bg2/quest "$REPO_DIR"/RA_Roderick/lib/quest.tpa \
    || { echo "check: the quest's sources pay gold or use MISC07 somewhere else than RA#ROD.baf (Ruling 8)"; FAILED=1; }
  # The dead-Vandermere fallback: one block while the captives are not yet freed, one (its own entry) after the rescue.
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",5)' '!Global("RA#PoFFreed","GLOBAL",1)' 'Dead("RA#VANDR")' 'SetGlobal("RA#PoF","GLOBAL",6)' 'AddJournalEntry(' "$PAUSE1" "$PAUSE2" \
    || { echo "check: RA#ROD.BCS: the dead-Vandermere fallback (RA#PoFFreed not 1) is wrong"; FAILED=1; }
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",5)' 'Global("RA#PoFFreed","GLOBAL",1)' 'Dead("RA#VANDR")' 'SetGlobal("RA#PoF","GLOBAL",6)' 'AddJournalEntry(' "$PAUSE1" "$PAUSE2" \
    || { echo "check: RA#ROD.BCS: the dead-Vandermere fallback after the rescue (RA#PoFFreed 1, entry @5497) is missing"; FAILED=1; }
fi
# The journal entries name the house, the Bridge District, and (for the next step) the Temple of Ilmater in the Slums.
for n in 5490 5491 5492 5495 5496 5497; do
  qtext $n | /usr/bin/grep -q 'Bridge District' || { echo "check: the step 5 journal entry @$n does not name the Bridge District"; FAILED=1; }
  qtext $n | /usr/bin/grep -q 'cellar' || { echo "check: the step 5 journal entry @$n does not name the cellar"; FAILED=1; }
done
for n in 5495 5496 5497; do
  qtext $n | /usr/bin/grep -q 'Temple of Ilmater' || { echo "check: the step 5 journal entry @$n does not name the Temple of Ilmater"; FAILED=1; }
done
qtext 5495 | /usr/bin/grep -q 'strongbox' || { echo "check: the journal entry @5495 (the house is done, the gold is paid) does not mention the strongbox"; FAILED=1; }
qtext 5497 | /usr/bin/grep -q 'after the captives had been freed' || { echo "check: @5497 (Vandermere dead after the rescue) does not say the captives were freed first"; FAILED=1; }
qtext 5498 | /usr/bin/grep -q 'back in Athkatla' || { echo "check: the pause journal entry @5498 does not say the search waits until the party is back in Athkatla"; FAILED=1; }
qtext 5505 | /usr/bin/grep -q 'Bridge District\|Vandermere' || { echo "check: the map note @5505 does not name Vandermere's house"; FAILED=1; }
# Only the Tomas talk of step 4 sets RA#PoF 5; nothing in the house's scripts or talk writes the Elara or Isolde globals.
! /usr/bin/grep -rqE 'ED#|IS#' "$REPO_DIR"/RA_Roderick/bg2/quest/vandr.* "$REPO_DIR"/RA_Roderick/bg2/quest/ar052[78].baf "$REPO_DIR"/RA_Roderick/bg2/quest/vgrd.baf \
  || { echo "check: the house's files touch ED#/IS# globals"; FAILED=1; }

# ----------------------------------------------------------------------------
# Quest step 6 and the reward: Tomas's closing talk (RA#PoF 7 -> 8, RA#PoFUnforgiven), Voss's
# closing state (RA#PoF 8 -> 9, RA#LIE3, 24000 XP), the fallbacks when either is dead, and the
# pause rules of every quest block. RA#LIE3.ITM is asserted with the item test above.
# ----------------------------------------------------------------------------
ORDER="python3 -I $REPO_DIR/tools/tests/dlg_order.py"
squash_d() { # decompiled .d files -> one line, comments and all whitespace removed
  python3 -I -c 'import re, sys
for f in sys.argv[1:]:
    t = re.sub(r"/\*.*?\*/", "", open(f, encoding="latin-1").read(), flags=re.S)
    sys.stdout.write(re.sub(r"\s+", "", t))' "$@"
}
PAUSE_RX='!Global\("CHAPTER","GLOBAL",'$Q_CH4'\)!Global\("CHAPTER","GLOBAL",'$Q_CH5'\)'
if decomp RA#TOMAS.DLG && decomp RA#RODJ.DLG; then
  T="$WORK/out/RA#TOMAS.d"
  J="$WORK/out/RA#RODJ.d"
  # The closing state is tested before the states that also match RA#PoF 7 (again, wait7, after).
  $ORDER "$T" '^Global\("RA#PoF","GLOBAL",7\)IsValidForPartyDialogue\("RA#ROD"\)'"$PAUSE_RX"'$' \
      '^!InParty\("RA#ROD"\)$' '^GlobalGT\("RA#PoF","GLOBAL",4\)GlobalLT\("RA#PoF","GLOBAL",7\)$' '^Global\("RA#PoF","GLOBAL",7\)$' '^GlobalGT\("RA#PoF","GLOBAL",7\)$' \
    || { echo "check: RA#TOMAS.d: the closing state (RA#PoF 7) is not tested before the other states (again, wait7, after, no_rod)"; FAILED=1; }
  $FLOW --from '^Global\("RA#PoF","GLOBAL",7\)IsValidForPartyDialogue\("RA#ROD"\)'"$PAUSE_RX"'$' 'SetGlobal("RA#PoF","GLOBAL",8)' "$T" "$J" \
    || { echo "check: RA#TOMAS.d: the closing state does not reach RA#PoF 8"; FAILED=1; }
  # RA#PoFUnforgiven: exactly two transitions set it, with RA#PoF 8; each one's condition is vengeance, or
  # no rescue-first (Redemption 0) or a rebuke (trust 0). The third transition (the guarded beginning) sets only RA#PoF 8.
  $FLOW 2 'SetGlobal("RA#PoFUnforgiven","GLOBAL",1)' 'SetGlobal("RA#PoF","GLOBAL",8)' "$T" "$J" \
    || { echo "check: RA#TOMAS.d/RA#RODJ.d: exactly two transitions must set RA#PoFUnforgiven 1, and reach RA#PoF 8"; FAILED=1; }
  $FLOW 3 'SetGlobal("RA#PoF","GLOBAL",8)' 'SetGlobal("RA#PoF","GLOBAL",8)' "$T" "$J" \
    || { echo "check: RA#TOMAS.d/RA#RODJ.d: exactly three transitions (vengeance, unforgiven, hope) must set RA#PoF 8"; FAILED=1; }
  sq=$(squash_d "$J" "$T")
  # The three endings exclude each other (the engine may test transitions in either order).
  python3 -I - "$sq" <<'PYEOFS' || { echo "check: the three endings of Tomas's closing talk (vengeance, unforgiven, hope) are missing or do not exclude each other"; FAILED=1; }
import re, sys
t = sys.argv[1]
G = 'Global("RA#PoF%s","GLOBAL",%d)'
V1, R0, T0 = G % ("Vengeance", 1), G % ("Redemption", 0), G % ("Trust", 0)
want = {
    "veng": ('IF~' + V1 + '~THENDO~SetGlobal("RA#PoF","GLOBAL",8)SetGlobal("RA#PoFUnforgiven","GLOBAL",1)~', [V1]),
    "unf": ('IF~!' + V1 + 'OR(2)' + R0 + T0 + '~THENDO~SetGlobal("RA#PoF","GLOBAL",8)SetGlobal("RA#PoFUnforgiven","GLOBAL",1)~', ["!" + V1, "OR(2)" + R0 + T0]),
    "hope": ('IF~!' + V1 + '!' + R0 + '!' + T0 + '~THENDO~SetGlobal("RA#PoF","GLOBAL",8)~UNSOLVED_JOURNAL', ["!" + V1, "!" + R0, "!" + T0]),
}
for k, (text, _) in want.items():
    if t.count(text) != 1:
        print("%s: %d transitions" % (k, t.count(text)))
        sys.exit(1)
# every transition that sets PoF 8 is one of the three, and Unforgiven is set exactly twice
if t.count('SetGlobal("RA#PoF","GLOBAL",8)') != 3 or t.count('SetGlobal("RA#PoFUnforgiven","GLOBAL",1)') != 2:
    print("unexpected transitions that set RA#PoF 8 or RA#PoFUnforgiven")
    sys.exit(1)
# Pairwise exclusion: some condition of one is the negation of a condition of the other, or of the OR's
# arms (vengeance is 1 in "veng" and is negated in the others; "unf" needs one of Redemption 0 / Trust 0, "hope" negates both).
def neg(c):
    return c[1:] if c.startswith("!") else "!" + c
conds = {k: v[1] for k, v in want.items()}
def excl(a, b):
    for x in conds[a]:
        for y in conds[b]:
            if y == neg(x):
                return True
    return False
ok = excl("veng", "unf") and excl("veng", "hope")
# unf vs hope: unf = OR(R0, T0), hope = !R0 and !T0: the OR arms are each negated by a hope condition
ok = ok and ("OR(2)" + R0 + T0) in conds["unf"] and ("!" + R0) in conds["hope"] and ("!" + T0) in conds["hope"]
sys.exit(0 if ok else 1)
PYEOFS
  # Each ending adds a journal entry; two of them name the Temple of Ilmater and Voss's Sea's Bounty.
  [ "$(/usr/bin/grep -c 'SetGlobal("RA#PoF","GLOBAL",8)' "$J")" = 3 ] && [ "$(/usr/bin/grep -c 'UNSOLVED_JOURNAL' "$J")" -ge 3 ] \
    || { echo "check: RA#RODJ.d: each of the three endings of the closing talk must open a journal entry"; FAILED=1; }
  [ "$(/usr/bin/grep -c 'EXTERN ~RA#RODJ~' "$T")" -ge 11 ] || { echo "check: RA#TOMAS.d has too few Roderick interjections (EXTERN RA#RODJ)"; FAILED=1; }
fi
for n in 5620 5621 5622; do
  qtext $n | /usr/bin/grep -q 'Temple of Ilmater' || { echo "check: the step 6 journal entry @$n does not name the Temple of Ilmater"; FAILED=1; }
  qtext $n | /usr/bin/grep -q "Sea's Bounty" || { echo "check: the step 6 journal entry @$n does not name the Sea's Bounty"; FAILED=1; }
done
for n in 5660 5661; do
  qtext $n | /usr/bin/grep -q "Sea's Bounty" || { echo "check: the closing journal entry @$n does not name the Sea's Bounty"; FAILED=1; }
done
# Voss: the reward state (RA#PoF 8) is tested before the states that also match 8 (again was 2-7; after is 9 only),
# and its last transition gives everything once and closes the quest.
if decomp RA#VOSS.DLG && decomp RA#RODJ.DLG; then
  V="$WORK/out/RA#VOSS.d"
  J="$WORK/out/RA#RODJ.d"
  $ORDER "$V" '^Global\("RA#PoF","GLOBAL",8\)'"$PAUSE_RX"'$' '^GlobalGT\("RA#PoF","GLOBAL",1\)GlobalLT\("RA#PoF","GLOBAL",8\)$' '^GlobalGT\("RA#PoF","GLOBAL",8\)$' '^Global\("RA#PoF","GLOBAL",8\)$' \
    || { echo "check: RA#VOSS.d: the reward state (RA#PoF 8) is not tested before again, after and the paused wait state"; FAILED=1; }
  /usr/bin/grep -qF 'GlobalGT("RA#PoF","GLOBAL",7)' "$V" && { echo "check: RA#VOSS.d: the 'after' state still answers at RA#PoF 8 (it must start at 9)"; FAILED=1; }
  $FLOW --from '^Global\("RA#PoF","GLOBAL",8\)'"$PAUSE_RX"'$' 'SetGlobal("RA#PoF","GLOBAL",9)' "$V" "$J" \
    || { echo "check: RA#VOSS.d: the reward state does not reach RA#PoF 9"; FAILED=1; }
  # Both Roderick answers (after Unforgiven or not) reach the reward.
  $FLOW --from '^Global\("RA#PoF","GLOBAL",8\)'"$PAUSE_RX"'$' 'CreateItem("RA#LIE3",0,0,0)' "$V" "$J" \
    || { echo "check: RA#VOSS.d: the reward state does not reach CreateItem RA#LIE3"; FAILED=1; }
  sqv=$(squash_d "$V")
  case "$sqv" in
    *'ActionOverride(Player1,DestroyItem("RA#LIE2"))ActionOverride(Player2,DestroyItem("RA#LIE2"))ActionOverride(Player3,DestroyItem("RA#LIE2"))ActionOverride(Player4,DestroyItem("RA#LIE2"))ActionOverride(Player5,DestroyItem("RA#LIE2"))ActionOverride(Player6,DestroyItem("RA#LIE2"))ActionOverride("RA#ROD",CreateItem("RA#LIE3",0,0,0))ActionOverride("RA#ROD",EquipMostDamagingMelee())AddexperienceParty(24000)SetGlobal("RA#PoF","GLOBAL",9)RealSetGlobalTimer("RA#FrTimer","GLOBAL",NINE_HOURS)AddJournalEntry('*',QUEST_DONE)~EXIT'*) ;;
    *) echo "check: RA#VOSS.d: the last transition must destroy RA#LIE2 on Player1-6, give RA#LIE3 to RA#ROD, give 24000 XP, set RA#PoF 9, restart RA#FrTimer and close the quest (QUEST_DONE)"; FAILED=1 ;;
  esac
  [ "$(/usr/bin/grep -c 'AddexperienceParty' "$V")" = 1 ] && [ "$(/usr/bin/grep -c 'CreateItem("RA#LIE3"' "$V")" = 1 ] \
    || { echo "check: RA#VOSS.d: the XP and the sword must be given in exactly one transition"; FAILED=1; }
  # Roderick answers Voss in his own voice (the two answers and the sword line are RA#RODJ's).
  [ "$(/usr/bin/grep -c 'EXTERN ~RA#RODJ~' "$V")" -ge 3 ] || { echo "check: RA#VOSS.d has too few Roderick interjections (EXTERN RA#RODJ)"; FAILED=1; }
fi
# Voss's script starts the reward talk at RA#PoF 8 like the first one.
if decomp RA#VOSS.BCS; then
  $BLKQ any "$WORK/out/RA#VOSS.baf" 'Global("RA#PoF","GLOBAL",8)' 'IsValidForPartyDialogue("RA#ROD")' 'StartDialogNoSet([PC])' 'RealGlobalTimerExpired("RA#PoFVossTimer","GLOBAL")' "$PAUSE1" "$PAUSE2" \
    || { echo "check: RA#VOSS.BCS does not start the reward talk at RA#PoF 8 with Roderick valid for party dialogue"; FAILED=1; }
  # Quiet while the party lacks RA#NOTE1: Voss's death block in Roderick's script (below) holds it.
fi
# Roderick's script: Tomas dead at RA#PoF 7 and Voss dead at RA#PoF 8 each move the quest on; Voss's death
# at RA#PoF 1 stays quiet without RA#NOTE1.
if decomp RA#ROD.BCS; then
  B="$WORK/out/RA#ROD.baf"
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#PoF","GLOBAL",7)' 'Dead("RA#TOMAS")' 'SetGlobal("RA#PoF","GLOBAL",8)' 'SetGlobal("RA#PoFUnforgiven","GLOBAL",1)' 'AddJournalEntry(' "$PAUSE1" "$PAUSE2" \
    || { echo "check: RA#ROD.BCS has no block that sets RA#PoF 8 and RA#PoFUnforgiven when Tomas is dead at RA#PoF 7"; FAILED=1; }
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#PoF","GLOBAL",8)' 'Dead("RA#VOSS")' 'SetGlobal("RA#PoF","GLOBAL",9)' \
      'ActionOverride(Player1,DestroyItem("RA#LIE2"))' 'ActionOverride(Player6,DestroyItem("RA#LIE2"))' 'ActionOverride("RA#ROD",CreateItem("RA#LIE3",0,0,0))' 'ActionOverride("RA#ROD",EquipMostDamagingMelee())' 'AddexperienceParty(24000)' ',QUEST_DONE)' "$PAUSE1" "$PAUSE2" \
    || { echo "check: RA#ROD.BCS has no block that closes the quest (RA#LIE3, XP, RA#PoF 9) when Voss is dead at RA#PoF 8"; FAILED=1; }
  all=$($BLKQ count "$B" 'Global("RA#PoF","GLOBAL",1)' 'Dead("RA#VOSS")')
  quiet=$($BLKQ count "$B" 'Global("RA#PoF","GLOBAL",1)' 'Dead("RA#VOSS")' 'PartyHasItem("RA#NOTE1")')
  [ "$all" -ge 1 ] && [ "$all" = "$quiet" ] || { echo "check: RA#ROD.BCS: Voss's death block (RA#PoF 1) fires without RA#NOTE1 in the party ($quiet of $all)"; FAILED=1; }
  # No other block gives the reward or the XP.
  [ "$($BLKQ count "$B" 'AddexperienceParty(24000)')" = 1 ] || { echo "check: RA#ROD.BCS must give the 24000 XP in exactly one block"; FAILED=1; }
fi
# Pause rules: every block of Roderick's script and of the quest's area scripts that names an RA#PoF global is quiet in
# chapters 4 and 5, and every one that starts something (creates a creature, adds a map note or starts a talk) names Roderick
# in the party.
for f in RA#ROD AR0313 AR0300 AR0408 AR0500 AR0527 AR0528; do
  if decomp $f.BCS; then
    B="$WORK/out/$f.baf"
    all=$($BLKQ count "$B" 'RA#PoF')
    quiet=$($BLKQ count "$B" 'RA#PoF' "$PAUSE1" "$PAUSE2")
    # The one block that is allowed (and meant) to fire in a paused chapter: the note that the search waits.
    [ "$f" != "RA#ROD" ] || quiet=$((quiet + $($BLKQ count "$B" 'RA#PoFPauseNote') + $($BLKQ count "$B" 'RA#Friend' 'RA#PoF"')))
    [ "$all" -ge 1 ] && [ "$all" = "$quiet" ] || { echo "check: $f.BCS: a quest block is not paused in chapters 4 and 5 ($quiet of $all)"; FAILED=1; }
    for act in 'CreateCreature(' 'AddMapNote' 'StartDialog'; do
      a=$($BLKQ count "$B" 'RA#PoF' "$act")
      b=$($BLKQ count "$B" 'RA#PoF' "$act" 'InParty(')
      [ "$a" = "$b" ] || { echo "check: $f.BCS: a quest block that uses $act does not name Roderick in the party ($b of $a)"; FAILED=1; }
    done
  fi
done
# The creature scripts that start a talk are paused too.
for f in RA#VOSS RA#TOMAS RA#VANDR; do
  if decomp $f.BCS; then
    B="$WORK/out/$f.baf"
    a=$($BLKQ count "$B" 'StartDialog')
    b=$($BLKQ count "$B" 'StartDialog' '("RA#ROD")' "$PAUSE1" "$PAUSE2")
    [ "$a" = "$b" ] || { echo "check: $f.BCS: a block that starts a talk is not paused or does not name Roderick ($b of $a)"; FAILED=1; }
  fi
done
# Ruling 10: one once-only journal entry when the quest is under way (RA#PoF 1-8) and the chapter is 4, in no other chapter.
if decomp RA#ROD.BCS; then
  B="$WORK/out/RA#ROD.baf"
  [ "$($BLKQ count "$B" 'RA#PoFPauseNote')" = 1 ] && \
  $BLKQ any "$B" 'InParty(Myself)' 'GlobalGT("RA#PoF","GLOBAL",0)' 'GlobalLT("RA#PoF","GLOBAL",9)' 'Global("RA#PoFPauseNote","GLOBAL",0)' "Global(\"CHAPTER\",\"GLOBAL\",$Q_CH4)" 'SetGlobal("RA#PoFPauseNote","GLOBAL",1)' 'AddJournalEntry(' \
    || { echo "check: RA#ROD.BCS has no once-only block that writes the pause journal entry at RA#PoF 1-8 in chapter $Q_CH4"; FAILED=1; }
fi
# The quest's states in RA#RODJ never fire in Throne of Bhaal (EET merges RA#R25J into RA#RODJ).
if decomp RA#RODJ.DLG; then
  J="$WORK/out/RA#RODJ.d"
  CH7G='!GlobalGT("CHAPTER","GLOBAL",'$Q_CH7')'
  for st in 'Global("RA#PoF","GLOBAL",0)Global("RA#PoFTimerOn"' 'Global("RA#PoF","GLOBAL",2)Global("RA#PoFDay"' 'Global("RA#PoF","GLOBAL",3)PartyHasItem("RA#LEDGR")'; do
    a=$(squash_d "$J" | grep -o "IF~$(printf '%s' "$st" | sed 's/[][\.*^$/]/\\&/g')[^~]*~" | wc -l | tr -d ' ')
    b=$(squash_d "$J" | grep -o "IF~$(printf '%s' "$st" | sed 's/[][\.*^$/]/\\&/g')[^~]*~" | grep -cF "$CH7G")
    [ "$a" -ge 1 ] && [ "$a" = "$b" ] || { echo "check: RA#RODJ.d: a quest state ($st) does not carry $CH7G ($b of $a)"; FAILED=1; }
  done
fi
# The reward is only given where RA#PoF says so.
! /usr/bin/grep -rq 'RA#LIE3' "$REPO_DIR"/RA_Roderick/bg2/quest/rod_quest.d "$REPO_DIR"/RA_Roderick/bg2/quest/tomas.d "$REPO_DIR"/RA_Roderick/bg2/quest/vandr.d \
  || { echo "check: a dialogue other than Voss's gives RA#LIE3"; FAILED=1; }

# Text: every string of the quest is in quest.tra, numbered @5000-@5999, and the quest's sources hold no text.
bad=$(/usr/bin/grep -oE '^@[0-9]+' "$REPO_DIR/RA_Roderick/tra/english/quest.tra" | tr -d '@' | awk '$1 < 5000 || $1 > 5999' | tr '\n' ' ')
[ -z "$bad" ] || { echo "check: quest.tra has numbers outside @5000-@5999: $bad"; FAILED=1; }
for n in $(cat "$REPO_DIR"/RA_Roderick/bg2/quest/* "$REPO_DIR"/RA_Roderick/bg2/baf/RA#ROD.baf "$REPO_DIR"/RA_Roderick/lib/quest.tpa | /usr/bin/grep -v '^[[:space:]]*//' | /usr/bin/grep -oE '@5[0-9]{3}' | sort -u); do
  /usr/bin/grep -qE "^$n " "$REPO_DIR/RA_Roderick/tra/english/quest.tra" || { echo "check: $n is used but not defined in quest.tra"; FAILED=1; }
done
! /usr/bin/grep -rqE 'SAY ~|REPLY ~|JOURNAL ~|AddJournalEntry\("' "$REPO_DIR"/RA_Roderick/bg2/quest \
  || { echo "check: bg2/quest holds text outside quest.tra"; FAILED=1; }

# ----------------------------------------------------------------------------
# Friendship talks (lib/bg2.tpa ra_friend_next, bg2/dlg/friendship.d, the friendship
# blocks of bg2/baf/RA#ROD.baf, tra/english/friendship.tra @6000-@6999).
# ----------------------------------------------------------------------------
FRQ="python3 -I $REPO_DIR/tools/tests/friend_checks.py"
FR_DELAY=$(cfg ra_friend_delay)
[ "$FR_DELAY" = 2700 ] || { echo "check: lib/config.tpa ra_friend_delay is not 2700 (got '$FR_DELAY')"; FAILED=1; }
# The decompiler writes 2700 as NINE_HOURS and 300 as ONE_HOUR (TIME.IDS).
FR_DELAY_D=NINE_HOURS
FR_GAP_D=ONE_HOUR
if decomp RA#RODJ.DLG; then
  J="$WORK/out/RA#RODJ.d"
  CH7G='!GlobalGT("CHAPTER","GLOBAL",'$Q_CH7')'
  # One opening state each for talks 1, 2 and 4; talk 3 has one per woman and the fallback (below).
  for n in 1 3 7 9 11 19 21; do
    a=$(squash_d "$J" | grep -o "IF~Global(\"RA#Friend\",\"GLOBAL\",$n)[^~]*~THEN" | wc -l | tr -d ' ')
    b=$(squash_d "$J" | grep -o "IF~Global(\"RA#Friend\",\"GLOBAL\",$n)[^~]*~THEN" | grep -cF "$CH7G")
    [ "$a" = 1 ] && [ "$b" = 1 ] || { echo "check: RA#RODJ.d: not exactly one opening state on RA#Friend $n with $CH7G ($b of $a)"; FAILED=1; }
  done
  out=$($FRQ replies "$J" "$FR_DELAY_D" "$Q_CH7") || { echo "check: RA#RODJ.d friendship states: $out"; FAILED=1; }
  for n in 1 3 5 7 9 11 13 15 17 19 21 23; do
    echo "$out" | grep -qx "$n" || { echo "check: RA#RODJ.d: no friendship opening state for RA#Friend $n found by friend_checks.py"; FAILED=1; }
  done

  # Talk 3 (RA#Friend 5): one variant per woman in the spec order (Elara, Isolde, Jaheira, Aerie,
  # Viconia, Mazzy, Nalia, Neera, Hexxat), a "backed off" variant for five of them, and the
  # none-in-party variant: 4 + 2 + 2 + 2 + 4 + 1 = 15 opening states with exclusive triggers.
  T3=$(squash_d "$J" | grep -o 'IF~Global("RA#Friend","GLOBAL",5)[^~]*~THEN')
  t3c() { printf '%s\n' "$T3" | grep -ci -e "$1"; }
  [ "$(printf '%s\n' "$T3" | grep -c .)" = 15 ] || { echo "check: RA#RODJ.d: talk 3 does not have 15 opening states ($(printf '%s\n' "$T3" | grep -c .))"; FAILED=1; }
  [ "$(printf '%s\n' "$T3" | grep -cF "$CH7G")" = 15 ] || { echo "check: RA#RODJ.d: a talk 3 state lacks $CH7G"; FAILED=1; }
  # Elara and Isolde play only after their refusal banter (RA#BElara / RA#BIsolde at least 3).
  [ "$(t3c '[^!]GlobalGT("RA#BElara","GLOBAL",2)')" = 2 ] || { echo "check: RA#RODJ.d: Elara's talk 3 states are not exactly two, both on RA#BElara > 2"; FAILED=1; }
  [ "$(t3c '[^!]GlobalGT("RA#BIsolde","GLOBAL",2)')" = 2 ] || { echo "check: RA#RODJ.d: Isolde's talk 3 states are not exactly two, both on RA#BIsolde > 2"; FAILED=1; }
  # The "backed off" variants: only Elara, Isolde, Jaheira, Aerie and Viconia, each once, and their plain twin the negation.
  [ "$(t3c 'Rom')" = 10 ] || { echo "check: RA#RODJ.d: talk 3 has $(t3c Rom) states that read a romance global (want 10: 5 women x variant and twin)"; FAILED=1; }
  [ "$(t3c '[^!]Global("ED#E2RomActive","GLOBAL",1)')" = 1 ] && [ "$(t3c '!Global("ED#E2RomActive","GLOBAL",1)')" = 1 ] \
    || { echo "check: RA#RODJ.d: talk 3 Elara variants do not split on ED#E2RomActive 1"; FAILED=1; }
  [ "$(t3c '[^!]Global("IS#I2RomActive","GLOBAL",1)')" = 1 ] && [ "$(t3c '!Global("IS#I2RomActive","GLOBAL",1)')" = 1 ] \
    || { echo "check: RA#RODJ.d: talk 3 Isolde variants do not split on IS#I2RomActive 1"; FAILED=1; }
  for w in Jaheira Aerie Viconia; do
    [ "$(t3c "[^!]GlobalGT(\"${w}RomanceActive\",\"GLOBAL\",0)")" = 1 ] && [ "$(t3c "[^!]Global(\"${w}RomanceActive\",\"GLOBAL\",0)")" = 1 ] \
      || { echo "check: RA#RODJ.d: talk 3 $w variants do not split on ${w}RomanceActive 1 or 2"; FAILED=1; }
    [ "$(t3c "[^!]InParty(\"$w\")")" = 2 ] || { echo "check: RA#RODJ.d: talk 3 does not have two $w states"; FAILED=1; }
  done
  for w in Mazzy Nalia Neera Hexxat; do
    [ "$(t3c "[^!]InParty(\"$w\")")" = 1 ] || { echo "check: RA#RODJ.d: talk 3 does not have exactly one $w state"; FAILED=1; }
  done
  # Mutually exclusive (random worlds), every state reachable, the fallback reaches the counter.
  v=$($FRQ variants "$J" 5 "$Q_CH7") || { echo "check: RA#RODJ.d talk 3 variants: $v"; FAILED=1; }
  fb='Global\("RA#Friend","GLOBAL",5\).*OR\(2\)!InParty\("Hexxat"\)!IsValidForPartyDialogue\("Hexxat"\)'
  [ "$(python3 -I "$REPO_DIR/tools/tests/dlg_reach.py" "$J" --count "$fb")" = 1 ] || { echo "check: RA#RODJ.d: talk 3 has no single fallback (none in party) state"; FAILED=1; }
  python3 -I "$REPO_DIR/tools/tests/dlg_reach.py" "$J" "$fb" 'IncrementGlobal("RA#Friend","GLOBAL",1)' 'Global\("RA#Friend","GLOBAL",5\)' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    || { echo "check: RA#RODJ.d: a talk 3 state does not reach the counter raise"; FAILED=1; }
  # Talk 4 (RA#Friend 7): the mocking reply sets RA#FrMocked only while RA#FrSupport is 0 (two copies, exclusive triggers).
  m=$($FRQ mock "$J" "$Q_CH7") || { echo "check: RA#RODJ.d talk 4 mocking reply: $m"; FAILED=1; }
  python3 -I "$REPO_DIR/tools/tests/dlg_exclude.py" 'SetGlobal("RA#FrMocked","GLOBAL",1)' 'SetGlobal("RA#FrSupport"' "$J" \
    || { echo "check: RA#RODJ.d: talk 4 sets RA#FrSupport after RA#FrMocked"; FAILED=1; }

  # Talk 5 (RA#Friend 9): hearing him out sets RA#FrFamily 1 (one reply), nothing else sets a flag.
  m=$($FRQ setters "$J" 9 'SetGlobal("RA#FrFamily","GLOBAL",1)') || { echo "check: RA#RODJ.d talk 5 flags: $m"; FAILED=1; }
  # Talk 6 (RA#Friend 11): one reply opens up (RA#FrHeritage 1), one shuts him out (2), never both on one path.
  m=$($FRQ setters "$J" 11 'SetGlobal("RA#FrHeritage","GLOBAL",1)' 'SetGlobal("RA#FrHeritage","GLOBAL",2)') || { echo "check: RA#RODJ.d talk 6 flags: $m"; FAILED=1; }
  python3 -I "$REPO_DIR/tools/tests/dlg_exclude.py" 'SetGlobal("RA#FrHeritage","GLOBAL",1)' 'SetGlobal("RA#FrHeritage","GLOBAL",2)' "$J" \
    || { echo "check: RA#RODJ.d: a path sets RA#FrHeritage 2 after 1"; FAILED=1; }
  python3 -I "$REPO_DIR/tools/tests/dlg_exclude.py" 'SetGlobal("RA#FrHeritage","GLOBAL",2)' 'SetGlobal("RA#FrHeritage","GLOBAL",1)' "$J" \
    || { echo "check: RA#RODJ.d: a path sets RA#FrHeritage 1 after 2"; FAILED=1; }
  # Talk 7 (RA#Friend 13): support sets RA#FrSupport 1; the mocking reply sets RA#FrMocked 1 only while RA#FrSupport is 0
  # (two copies, exclusive triggers); no path sets one flag after the other.
  m=$($FRQ mock "$J" "$Q_CH7" 13 support) || { echo "check: RA#RODJ.d talk 7 flags: $m"; FAILED=1; }
  python3 -I "$REPO_DIR/tools/tests/dlg_exclude.py" 'SetGlobal("RA#FrSupport","GLOBAL",1)' 'SetGlobal("RA#FrMocked"' "$J" \
    || { echo "check: RA#RODJ.d: talk 7 sets RA#FrMocked after RA#FrSupport"; FAILED=1; }
  # Talk 7 has two opening states, split on RA#PoFTomasLost 0 / 1 (the confession was made / Tomas died first), exclusive and exhaustive.
  T7=$(squash_d "$J" | grep -o 'IF~Global("RA#Friend","GLOBAL",13)[^~]*~THEN')
  [ "$(printf '%s\n' "$T7" | grep -c .)" = 2 ] && [ "$(printf '%s\n' "$T7" | grep -cF "$CH7G")" = 2 ] \
    && [ "$(printf '%s\n' "$T7" | grep -cF 'Global("RA#PoFTomasLost","GLOBAL",0)')" = 1 ] && [ "$(printf '%s\n' "$T7" | grep -cF 'Global("RA#PoFTomasLost","GLOBAL",1)')" = 1 ] \
    || { echo "check: RA#RODJ.d: talk 7 is not two opening states with $CH7G, split on RA#PoFTomasLost 0 / 1"; FAILED=1; }
  v=$($FRQ variants "$J" 13 "$Q_CH7") || { echo "check: RA#RODJ.d talk 7 variants: $v"; FAILED=1; }
  # Talk 8 (RA#Friend 15): Justice 1 (forgiven or not), Vengeance 1 (one state: the quest always gives Unforgiven 1 then),
  # neither (forgiven or not): 5 opening states, exclusive and exhaustive over the flags (each 0 or 1).
  T8=$(squash_d "$J" | grep -o 'IF~Global("RA#Friend","GLOBAL",15)[^~]*~THEN')
  t8c() { printf '%s\n' "$T8" | grep -cF -e "$1"; }
  [ "$(printf '%s\n' "$T8" | grep -c .)" = 5 ] || { echo "check: RA#RODJ.d: talk 8 does not have 5 opening states ($(printf '%s\n' "$T8" | grep -c .))"; FAILED=1; }
  [ "$(t8c "$CH7G")" = 5 ] || { echo "check: RA#RODJ.d: a talk 8 state lacks $CH7G"; FAILED=1; }
  [ "$(t8c 'Global("RA#PoFUnforgiven","GLOBAL",0)')" = 2 ] && [ "$(t8c 'Global("RA#PoFUnforgiven","GLOBAL",1)')" = 2 ] \
    || { echo "check: RA#RODJ.d: talk 8 does not split forgiven / not forgiven on RA#PoFUnforgiven 0 / 1 for Justice and for neither"; FAILED=1; }
  [ "$(t8c 'Global("RA#PoFJustice","GLOBAL",1)')" = 2 ] && [ "$(t8c 'Global("RA#PoFVengeance","GLOBAL",1)')" = 1 ] \
    && [ "$(t8c 'Global("RA#PoFJustice","GLOBAL",0)')" = 2 ] && [ "$(t8c 'Global("RA#PoFVengeance","GLOBAL",0)')" = 4 ] \
    || { echo "check: RA#RODJ.d: talk 8 states do not split on RA#PoFJustice 1 (2), RA#PoFVengeance 1 (1) and neither (2)"; FAILED=1; }
  v=$($FRQ variants "$J" 15 "$Q_CH7") || { echo "check: RA#RODJ.d talk 8 variants: $v"; FAILED=1; }
  python3 -I "$REPO_DIR/tools/tests/dlg_reach.py" "$J" '^Global\("RA#Friend","GLOBAL",15\).*Global\("RA#PoFJustice","GLOBAL",1\)' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    '^Global\("RA#Friend","GLOBAL",15\).*Global\("RA#PoFVengeance","GLOBAL",1\)' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    '^Global\("RA#Friend","GLOBAL",15\).*Global\("RA#PoFJustice","GLOBAL",0\)' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    || { echo "check: RA#RODJ.d: a talk 8 state does not reach the counter raise"; FAILED=1; }
  # Talk 9 (RA#Friend 17): whose romance. Seven opening states in the order Elara, Isolde, Jaheira, Aerie, Viconia,
  # Anomen, none, exclusive by negating every earlier one. Elara and Isolde need value 1; the vanilla romances 1 or 2.
  T9=$(squash_d "$J" | grep -o 'IF~Global("RA#Friend","GLOBAL",17)[^~]*~THEN')
  t9c() { printf '%s\n' "$T9" | grep -cF -e "$1"; }
  [ "$(printf '%s\n' "$T9" | grep -c .)" = 7 ] || { echo "check: RA#RODJ.d: talk 9 does not have 7 opening states ($(printf '%s\n' "$T9" | grep -c .))"; FAILED=1; }
  [ "$(t9c "$CH7G")" = 7 ] || { echo "check: RA#RODJ.d: a talk 9 state lacks $CH7G"; FAILED=1; }
  [ "$(t9c 'Global("ED#E2RomActive","GLOBAL",1)')" = 7 ] && [ "$(t9c '!Global("ED#E2RomActive","GLOBAL",1)')" = 6 ] \
    || { echo "check: RA#RODJ.d: talk 9 does not split on ED#E2RomActive 1 (Elara first, negated in the other six)"; FAILED=1; }
  [ "$(t9c 'Global("IS#I2RomActive","GLOBAL",1)')" = 6 ] && [ "$(t9c '!Global("IS#I2RomActive","GLOBAL",1)')" = 5 ] \
    || { echo "check: RA#RODJ.d: talk 9 does not split on IS#I2RomActive 1 (Isolde second, negated in the other five)"; FAILED=1; }
  for w in Jaheira Aerie Viconia Anomen; do
    [ "$(t9c "GlobalGT(\"${w}RomanceActive\",\"GLOBAL\",0)")" -ge 1 ] && [ "$(t9c "!GlobalGT(\"${w}RomanceActive\",\"GLOBAL\",2)")" -ge 1 ] \
      || { echo "check: RA#RODJ.d: talk 9 $w state does not read ${w}RomanceActive 1 or 2"; FAILED=1; }
  done
  v=$($FRQ variants "$J" 17 "$Q_CH7") || { echo "check: RA#RODJ.d talk 9 variants: $v"; FAILED=1; }
  [ "$v" = 7 ] || { echo "check: RA#RODJ.d talk 9: friend_checks.py counts '$v' states, want 7"; FAILED=1; }
  # Talk 10 (RA#Friend 19) and 11 (21): one opening state each; the gates are in the raise blocks.
  # Talk 12 (RA#Friend 23): one opening state per line that varies on RA#FrSupport 1, RA#FrMocked 1, neither.
  T12=$(squash_d "$J" | grep -o 'IF~Global("RA#Friend","GLOBAL",23)[^~]*~THEN')
  t12c() { printf '%s\n' "$T12" | grep -cF -e "$1"; }
  [ "$(printf '%s\n' "$T12" | grep -c .)" = 3 ] && [ "$(t12c "$CH7G")" = 3 ] \
    || { echo "check: RA#RODJ.d: talk 12 is not three opening states with $CH7G"; FAILED=1; }
  [ "$(t12c 'Global("RA#FrSupport","GLOBAL",1)')" = 1 ] && [ "$(t12c 'Global("RA#FrMocked","GLOBAL",1)')" = 1 ] \
    && [ "$(t12c 'Global("RA#FrSupport","GLOBAL",0)')" = 2 ] && [ "$(t12c 'Global("RA#FrMocked","GLOBAL",0)')" = 1 ] \
    || { echo "check: RA#RODJ.d: talk 12 states do not split on RA#FrSupport 1 / RA#FrMocked 1 (with RA#FrSupport 0) / neither"; FAILED=1; }
  v=$($FRQ variants "$J" 23 "$Q_CH7") || { echo "check: RA#RODJ.d talk 12 variants: $v"; FAILED=1; }
  [ "$v" = 3 ] || { echo "check: RA#RODJ.d talk 12: friend_checks.py counts '$v' states, want 3"; FAILED=1; }
  # Nothing in friendship.d sets RA#Friend except the counter reply, and talks 9-12 set no flag.
  ! squash_d "$J" | grep -q 'SetGlobal("RA#Friend"' || { echo "check: RA#RODJ.d: a friendship reply sets RA#Friend directly"; FAILED=1; }
  ! sed -n '/^\/\/ --- Talk 9/,$p' "$REPO_DIR/RA_Roderick/bg2/dlg/friendship.d" | /usr/bin/grep -q 'SetGlobal' || { echo "check: friendship.d: a reply of talks 9-12 sets a global"; FAILED=1; }
  python3 -I "$REPO_DIR/tools/tests/dlg_reach.py" "$J" '^Global\("RA#Friend","GLOBAL",17\)' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    '^Global\("RA#Friend","GLOBAL",19\)' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    '^Global\("RA#Friend","GLOBAL",21\)' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    '^Global\("RA#Friend","GLOBAL",23\)' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    || { echo "check: RA#RODJ.d: a talk 9-12 state does not reach the counter raise"; FAILED=1; }
fi
# The source with Elara's and Isolde's banter files present or missing (lib/bg2.tpa variables ra_fr_*):
# exclusive, the Elara and Isolde states are False() when the mod is missing, no other state names
# their globals except negated.
for world in present missing; do
  v=$($FRQ variants-src "$REPO_DIR/RA_Roderick/bg2/dlg/friendship.d" "$REPO_DIR/RA_Roderick/lib/bg2.tpa" "$Q_CH7" "$world" 5) \
    || { echo "check: friendship.d talk 3 with the banter files $world: $v"; FAILED=1; }
  # Talks 9 and 12 likewise: the Elara and Isolde romance variants are False() with their mod missing, every
  # other state has them negated (True()), no other state names an ED# or IS# global un-negated.
  v=$($FRQ variants-src "$REPO_DIR/RA_Roderick/bg2/dlg/friendship.d" "$REPO_DIR/RA_Roderick/lib/bg2.tpa" "$Q_CH7" "$world" 17) \
    || { echo "check: friendship.d talk 9 with the banter files $world: $v"; FAILED=1; }
  v=$($FRQ variants-src "$REPO_DIR/RA_Roderick/bg2/dlg/friendship.d" "$REPO_DIR/RA_Roderick/lib/bg2.tpa" "$Q_CH7" "$world" 23) \
    || { echo "check: friendship.d talk 12 with the banter files $world: $v"; FAILED=1; }
done
/usr/bin/grep -q 'ACTION_IF (FILE_EXISTS_IN_GAME ~ED#E2B.DLG~)' "$REPO_DIR/RA_Roderick/lib/bg2.tpa" && /usr/bin/grep -q 'ACTION_IF (FILE_EXISTS_IN_GAME ~IS#I2B.DLG~)' "$REPO_DIR/RA_Roderick/lib/bg2.tpa" \
  || { echo "check: lib/bg2.tpa does not test for ED#E2B.DLG and IS#I2B.DLG"; FAILED=1; }
if decomp RA#ROD.BCS; then
  B="$WORK/out/RA#ROD.baf"
  # First timer: once, the first time he is in the party in chapter 2 or later.
  $BLKQ any "$B" 'InParty(Myself)' 'GlobalGT("CHAPTER","GLOBAL",'$Q_GT')' 'Global("RA#Friend","GLOBAL",0)' 'Global("RA#FrTimerOn","GLOBAL",0)' 'SetGlobal("RA#FrTimerOn","GLOBAL",1)' "RealSetGlobalTimer(\"RA#FrTimer\",\"GLOBAL\",$FR_DELAY_D)" \
    || { echo "check: RA#ROD.BCS has no block that starts RA#FrTimer once (RA#FrTimerOn 0 to 1, chapter 2+)"; FAILED=1; }
  # Raise blocks: 0 -> 1 only with the latch set (an unset real timer counts as expired); 2 -> 3.
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#Friend","GLOBAL",0)' 'GlobalGT("CHAPTER","GLOBAL",'$Q_GT')' 'Global("RA#FrTimerOn","GLOBAL",1)' 'RealGlobalTimerExpired("RA#FrTimer","GLOBAL")' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    || { echo "check: RA#ROD.BCS has no raise block for RA#Friend 0 (chapter 2+, RA#FrTimerOn 1, timer expired)"; FAILED=1; }
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#Friend","GLOBAL",2)' 'RealGlobalTimerExpired("RA#FrTimer","GLOBAL")' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    || { echo "check: RA#ROD.BCS has no raise block for RA#Friend 2"; FAILED=1; }
  for n in 4 6; do
    $BLKQ any "$B" 'InParty(Myself)' "Global(\"RA#Friend\",\"GLOBAL\",$n)" 'RealGlobalTimerExpired("RA#FrTimer","GLOBAL")' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
      || { echo "check: RA#ROD.BCS has no raise block for RA#Friend $n"; FAILED=1; }
  done
  # Raise blocks of talks 5-8 (waiting values 8, 10, 12, 14): the timer and the talk's gate.
  if [ -f "$GAME_DIR/EET/EET.tp2" ]; then Q_CH3M=14; else Q_CH3M=2; fi
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#Friend","GLOBAL",8)' 'RealGlobalTimerExpired("RA#FrTimer","GLOBAL")' 'GlobalGT("RA#PoF","GLOBAL",0)' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    || { echo "check: RA#ROD.BCS has no raise block for RA#Friend 8 (timer expired, RA#PoF above 0)"; FAILED=1; }
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#Friend","GLOBAL",10)' 'RealGlobalTimerExpired("RA#FrTimer","GLOBAL")' 'GlobalGT("CHAPTER","GLOBAL",'$Q_CH3M')' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    || { echo "check: RA#ROD.BCS has no raise block for RA#Friend 10 (timer expired, chapter 3 or later)"; FAILED=1; }
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#Friend","GLOBAL",12)' 'RealGlobalTimerExpired("RA#FrTimer","GLOBAL")' 'GlobalGT("RA#PoF","GLOBAL",4)' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    || { echo "check: RA#ROD.BCS has no raise block for RA#Friend 12 (timer expired, RA#PoF 5 or more)"; FAILED=1; }
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#Friend","GLOBAL",14)' 'RealGlobalTimerExpired("RA#FrTimer","GLOBAL")' 'Global("RA#PoF","GLOBAL",9)' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    || { echo "check: RA#ROD.BCS has no raise block for RA#Friend 14 (timer expired, RA#PoF 9)"; FAILED=1; }
  # The quest block that moves RA#PoF 4 to 5 without a talk (Tomas dead) says so for talk 7.
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",4)' 'Dead("RA#TOMAS")' 'SetGlobal("RA#PoF","GLOBAL",5)' 'SetGlobal("RA#PoFTomasLost","GLOBAL",1)' \
    || { echo "check: RA#ROD.BCS: the Tomas-dead block does not set RA#PoFTomasLost 1"; FAILED=1; }
  [ "$($BLKQ count "$B" 'SetGlobal("RA#PoFTomasLost"')" = 1 ] || { echo "check: RA#ROD.BCS: RA#PoFTomasLost is set in other than one block"; FAILED=1; }
  # Chapter 6 skip: a waiting value whose talk gate fails is raised by 2 without a talk. The condition is the exact
  # negation of the raise gate (8: RA#PoF 0, 12: RA#PoF below 5, 14: RA#PoF below 9); no timer is needed.
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#Friend","GLOBAL",8)' 'GlobalGT("CHAPTER","GLOBAL",'$Q_CH6M')' 'Global("RA#PoF","GLOBAL",0)' 'IncrementGlobal("RA#Friend","GLOBAL",2)' \
    || { echo "check: RA#ROD.BCS has no chapter 6 skip block for RA#Friend 8 (RA#PoF 0)"; FAILED=1; }
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#Friend","GLOBAL",12)' 'GlobalGT("CHAPTER","GLOBAL",'$Q_CH6M')' 'GlobalLT("RA#PoF","GLOBAL",5)' 'IncrementGlobal("RA#Friend","GLOBAL",2)' \
    || { echo "check: RA#ROD.BCS has no chapter 6 skip block for RA#Friend 12 (RA#PoF below 5)"; FAILED=1; }
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#Friend","GLOBAL",14)' 'GlobalGT("CHAPTER","GLOBAL",'$Q_CH6M')' 'GlobalLT("RA#PoF","GLOBAL",9)' 'IncrementGlobal("RA#Friend","GLOBAL",2)' \
    || { echo "check: RA#ROD.BCS has no chapter 6 skip block for RA#Friend 14 (RA#PoF below 9)"; FAILED=1; }
  # Raise blocks of talks 9-12 (waiting values 16, 18, 20, 22). Talk 10 needs chapter 4 or later and RA#PoF 9; talks 11 and 12
  # need chapter 6 or later. There is no raise block for 24 (all done).
  if [ -f "$GAME_DIR/EET/EET.tp2" ]; then Q_CH4M=15; else Q_CH4M=3; fi
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#Friend","GLOBAL",16)' 'RealGlobalTimerExpired("RA#FrTimer","GLOBAL")' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    || { echo "check: RA#ROD.BCS has no raise block for RA#Friend 16"; FAILED=1; }
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#Friend","GLOBAL",18)' 'RealGlobalTimerExpired("RA#FrTimer","GLOBAL")' 'GlobalGT("CHAPTER","GLOBAL",'$Q_CH4M')' 'Global("RA#PoF","GLOBAL",9)' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
    || { echo "check: RA#ROD.BCS has no raise block for RA#Friend 18 (timer expired, chapter 4 or later, RA#PoF 9)"; FAILED=1; }
  for n in 20 22; do
    $BLKQ any "$B" 'InParty(Myself)' "Global(\"RA#Friend\",\"GLOBAL\",$n)" 'RealGlobalTimerExpired("RA#FrTimer","GLOBAL")' 'GlobalGT("CHAPTER","GLOBAL",'$Q_CH6M')' 'IncrementGlobal("RA#Friend","GLOBAL",1)' \
      || { echo "check: RA#ROD.BCS has no raise block for RA#Friend $n (timer expired, chapter 6 or later)"; FAILED=1; }
  done
  [ "$($BLKQ count "$B" 'Global("RA#Friend","GLOBAL",24)')" = 0 ] || { echo "check: RA#ROD.BCS: a block reads RA#Friend 24 (no raise block for 24)"; FAILED=1; }
  [ "$($BLKQ count "$B" 'IncrementGlobal("RA#Friend","GLOBAL",1)' 'Global("RA#Friend","GLOBAL",23)')" = 0 ] || { echo "check: RA#ROD.BCS: a raise block for 23"; FAILED=1; }
  # Skip of talk 10 (waiting value 18): chapter 6 or later and RA#PoF below 9 (the negation of chapter 4+ and RA#PoF 9 there).
  $BLKQ any "$B" 'InParty(Myself)' 'Global("RA#Friend","GLOBAL",18)' 'GlobalGT("CHAPTER","GLOBAL",'$Q_CH6M')' 'GlobalLT("RA#PoF","GLOBAL",9)' 'IncrementGlobal("RA#Friend","GLOBAL",2)' \
    || { echo "check: RA#ROD.BCS has no chapter 6 skip block for RA#Friend 18 (RA#PoF below 9)"; FAILED=1; }
  # Exactly the skip blocks (talks 5, 7, 8, 10), none with a timer.
  [ "$($BLKQ count "$B" 'IncrementGlobal("RA#Friend","GLOBAL",2)')" = 4 ] || { echo "check: RA#ROD.BCS: the chapter 6 skip blocks are not exactly 4"; FAILED=1; }
  [ "$($BLKQ count "$B" 'IncrementGlobal("RA#Friend","GLOBAL",2)' 'RealGlobalTimerExpired')" = 0 ] || { echo "check: RA#ROD.BCS: a skip block reads the timer"; FAILED=1; }
  [ "$($BLKQ count "$B" 'IncrementGlobal("RA#Friend","GLOBAL",2)' 'GlobalGT("CHAPTER","GLOBAL",'$Q_CH6M')')" = 4 ] || { echo "check: RA#ROD.BCS: a skip block does not wait for chapter 6"; FAILED=1; }
  # Start block: every start condition, OR(12) over 1, 3, ..., 23.
  odds=""; for n in 1 3 5 7 9 11 13 15 17 19 21 23; do odds="$odds Global(\"RA#Friend\",\"GLOBAL\",$n)"; done
  [ "$($BLKQ count "$B" 'StartDialogNoSet(Player1)' 'RA#Friend')" = 1 ] \
    || { echo "check: RA#ROD.BCS must have exactly one friendship start block"; FAILED=1; }
  # shellcheck disable=SC2086
  $BLKQ any "$B" 'InParty(Myself)' 'OR(12)' $odds 'IsValidForPartyDialogue(Myself)' 'IsValidForPartyDialogue(Player1)' '!StateCheck(Myself,STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])' \
      'RealGlobalTimerExpired("RA#FrGap","GLOBAL")' '!GlobalGT("CHAPTER","GLOBAL",'$Q_CH7')' 'StartDialogNoSet(Player1)' \
    || { echo "check: RA#ROD.BCS friendship start block lacks a start condition or the OR(12) over RA#Friend 1, 3, ..., 23"; FAILED=1; }
  [ "$($BLKQ count "$B" 'RA#Friend' 'RA#PoFRetry')" = 0 ] || { echo "check: RA#ROD.BCS: a friendship block reads RA#PoFRetry (ruling: RA#FrGap only)"; FAILED=1; }
  # The friendship blocks sit below every quest block.
  out=$($FRQ order "$B") || { echo "check: RA#ROD.BCS block order: $out"; FAILED=1; }
  # Every quest start block sets the short gap.
  qa=$($BLKQ count "$B" 'StartDialogNoSet(Player1)' 'RA#PoF"')
  qb=$($BLKQ count "$B" 'StartDialogNoSet(Player1)' 'RA#PoF"' "RealSetGlobalTimer(\"RA#FrGap\",\"GLOBAL\",$FR_GAP_D)")
  [ "$qa" -ge 3 ] && [ "$qa" = "$qb" ] || { echo "check: RA#ROD.BCS: a quest start block does not set RA#FrGap (300 s) ($qb of $qa)"; FAILED=1; }
  # The friendship start block sets the gap too and excludes every quest state of RA#RODJ that would answer first
  # (the letter talk, the Docks remark, the ledger talk): the exact negation of each trigger, one OR each.
  $BLKQ any "$B" 'StartDialogNoSet(Player1)' 'RA#Friend' "RealSetGlobalTimer(\"RA#FrGap\",\"GLOBAL\",$FR_GAP_D)" \
    || { echo "check: RA#ROD.BCS friendship start block does not set RA#FrGap"; FAILED=1; }
  # shellcheck disable=SC2086
  $BLKQ any "$B" 'StartDialogNoSet(Player1)' 'RA#Friend' 'OR(6)' '!Global("RA#PoF","GLOBAL",0)' 'Global("RA#PoFTimerOn","GLOBAL",0)' '!GlobalTimerExpired("RA#PoFStart","GLOBAL")' \
      '!GlobalGT("CHAPTER","GLOBAL",'$((Q_CH4 - 3))')' 'Global("CHAPTER","GLOBAL",'$Q_CH4')' 'Global("CHAPTER","GLOBAL",'$Q_CH5')' \
    || { echo "check: RA#ROD.BCS friendship start block does not exclude the letter talk (negation of the q1 trigger)"; FAILED=1; }
  $BLKQ any "$B" 'StartDialogNoSet(Player1)' 'RA#Friend' 'OR(6)' '!Global("RA#PoF","GLOBAL",2)' '!Global("RA#PoFDay","GLOBAL",0)' '!AreaCheck("AR0300")' 'TimeOfDay(NIGHT)' \
    || { echo "check: RA#ROD.BCS friendship start block does not exclude the Docks remark (q3_day)"; FAILED=1; }
  $BLKQ any "$B" 'StartDialogNoSet(Player1)' 'RA#Friend' 'OR(4)' '!Global("RA#PoF","GLOBAL",3)' '!PartyHasItem("RA#LEDGR")' \
    || { echo "check: RA#ROD.BCS friendship start block does not exclude the ledger talk (q3_ledger)"; FAILED=1; }
  # Talks 7 and 8 must not start right after the quest scene that unlocks them: each of the four places that
  # set RA#PoF 5 (Tomas talk done, Tomas dead) or 9 (Voss reward, Voss dead) restarts RA#FrTimer.
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",4)' 'Dead("RA#TOMAS")' 'SetGlobal("RA#PoF","GLOBAL",5)' "RealSetGlobalTimer(\"RA#FrTimer\",\"GLOBAL\",$FR_DELAY_D)" \
    || { echo "check: RA#ROD.BCS: the Tomas-dead block does not restart RA#FrTimer"; FAILED=1; }
  $BLKQ any "$B" 'Global("RA#PoF","GLOBAL",8)' 'Dead("RA#VOSS")' 'SetGlobal("RA#PoF","GLOBAL",9)' "RealSetGlobalTimer(\"RA#FrTimer\",\"GLOBAL\",$FR_DELAY_D)" \
    || { echo "check: RA#ROD.BCS: the Voss-dead block does not restart RA#FrTimer"; FAILED=1; }
fi
# The two dialogue places that set RA#PoF 5 (Tomas talk done) and 9 (Voss reward) restart RA#FrTimer in the same action.
pof_timer() { # FILE VALUE: some DO ~...~ action holding SetGlobal RA#PoF VALUE also holds the timer
  python3 -I - "$1" "$2" "$FR_DELAY_D" <<'PYEOF'
import re, sys
t = open(sys.argv[1], encoding="latin-1").read()
want = 'SetGlobal("RA#PoF","GLOBAL",%s)' % sys.argv[2]
timer = 'RealSetGlobalTimer("RA#FrTimer","GLOBAL",%s)' % sys.argv[3]
acts = [re.sub(r"\s+", "", a) for a in re.findall(r"DO ~(.*?)~", t, re.S)]
sys.exit(0 if any(want in a and timer in a for a in acts) else 1)
PYEOF
}
if decomp RA#TOMAS.DLG; then
  pof_timer "$WORK/out/RA#TOMAS.d" 5 || { echo "check: RA#TOMAS.d: the talk's end (RA#PoF 5) does not restart RA#FrTimer"; FAILED=1; }
fi
if decomp RA#VOSS.DLG; then
  pof_timer "$WORK/out/RA#VOSS.d" 9 || { echo "check: RA#VOSS.d: the reward (RA#PoF 9) does not restart RA#FrTimer"; FAILED=1; }
fi
# Text: friendship.tra holds @6000-@6999, every number used by friendship.d is defined, and the source holds no text.
FRT="$REPO_DIR/RA_Roderick/tra/english/friendship.tra"
[ -s "$FRT" ] || { echo "check: friendship.tra is missing"; FAILED=1; }
bad=$(/usr/bin/grep -oE '^@[0-9]+' "$FRT" 2>/dev/null | tr -d '@' | awk '$1 < 6000 || $1 > 6999' | tr '\n' ' ')
[ -z "$bad" ] || { echo "check: friendship.tra has numbers outside @6000-@6999: $bad"; FAILED=1; }
for n in $(/usr/bin/grep -v '^[[:space:]]*//' "$REPO_DIR/RA_Roderick/bg2/dlg/friendship.d" 2>/dev/null | /usr/bin/grep -oE '@[0-9]+' | sort -u); do
  /usr/bin/grep -qE "^$n " "$FRT" || { echo "check: $n is used by friendship.d but not defined in friendship.tra"; FAILED=1; }
done
! /usr/bin/grep -qE 'SAY ~|REPLY ~|JOURNAL ~' "$REPO_DIR/RA_Roderick/bg2/dlg/friendship.d" 2>/dev/null \
  || { echo "check: friendship.d holds text outside friendship.tra"; FAILED=1; }
[ -f "$REPO_DIR/RA_Roderick/bg2/dlg/friendship.d" ] || { echo "check: bg2/dlg/friendship.d is missing"; FAILED=1; }

# No @number is defined in two tra files (WeiDU keeps only one of them).
dups=$(cat "$REPO_DIR"/RA_Roderick/tra/english/*.tra | /usr/bin/grep -oE '^@[0-9]+' | sort | uniq -d | tr '\n' ' ')
[ -z "$dups" ] || { echo "check: tra strings defined twice: $dups"; FAILED=1; }

exit $FAILED
