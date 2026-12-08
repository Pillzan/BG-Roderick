#!/bin/sh
# Structural checks of the installed BG2:EE component 1 (Throne of Bhaal), run by check-install.sh
# while the mod is installed:
#
#   tools/tests/check-install.sh GAME_DIR tools/tests/tob-files.txt tools/tests/tob-checks.sh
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

# Assertions are added by later tasks.

decomp() { # NAME.EXT in override -> $WORK/out/NAME.d or NAME.baf
  (cd "$WORK" && "$WEIDU" --game . --use-lang en_US --out out "$OV/$1") >"$WORK/decomp.log" 2>&1
  case "$1" in
    *.DLG) want="$WORK/out/${1%.DLG}.d" ;;
    *) want="$WORK/out/${1%.BCS}.baf" ;;
  esac
  [ -s "$want" ] || { echo "check: could not decompile $1"; FAILED=1; return 1; }
}

# ----------------------------------------------------------------------------
# Task 4: the ToB shell on BG2:EE.
# ----------------------------------------------------------------------------
# NPC tables. BG2:EE's PDIALOG.2DA has the columns POST, JOIN, DREAM,
# 25POST, 25JOIN, 25DREAM, 25OVERRIDE; INTERDIA.2DA has FILE and 25FILE (there
# is no 25BANTER.2DA on BG2:EE; that table is EET's). The row is patched in
# place, once.
[ "$(/usr/bin/grep -cE '^RA#ROD[[:space:]]' "$OV/PDIALOG.2DA")" = 1 ] \
  || { echo "check: PDIALOG.2DA must have exactly one RA#ROD row"; FAILED=1; }
/usr/bin/grep -qE '^RA#ROD[[:space:]]+RA#RODP[[:space:]]+RA#RODJ[[:space:]]+RA#RODD[[:space:]]+RA#R25P[[:space:]]+RA#R25J[[:space:]]+RA#RODD[[:space:]]+RA#ROD25([[:space:]]|$)' "$OV/PDIALOG.2DA" \
  || { echo "check: PDIALOG.2DA row is not RA#ROD RA#RODP RA#RODJ RA#RODD RA#R25P RA#R25J RA#RODD RA#ROD25"; FAILED=1; }
[ "$(/usr/bin/grep -cE '^RA#ROD[[:space:]]' "$OV/INTERDIA.2DA")" = 1 ] \
  || { echo "check: INTERDIA.2DA must have exactly one RA#ROD row"; FAILED=1; }
/usr/bin/grep -qE '^RA#ROD[[:space:]]+RA#RODB[[:space:]]+RA#R25B([[:space:]]|$)' "$OV/INTERDIA.2DA" \
  || { echo "check: INTERDIA.2DA row is not RA#ROD RA#RODB RA#R25B"; FAILED=1; }

# RA#RODT.CRE: RA#ROD raised to ToB (Thief 21, XP 2500000, as the vanilla ToB
# joiners), same script name and death variable, ToB dialogue and script.
python3 -I "$REPO_DIR/tools/tests/cre.py" "$OV/RA#RODT.CRE" xp=2500000 class=4 alignment=0x31 level=21 thac0=10 \
  saves=8/4/7/11/5 hp_max=69 script_name=RA#ROD dialog=RA#R25P override_script=RA#ROD25 default_script= \
  small_portrait=RA#RODS large_portrait=RA#RODL general=1 \
  || { echo "check: RA#RODT.CRE fields wrong"; FAILED=1; }
[ "$(od -An -tx1 -j $((0x244)) -N4 "$OV/RA#RODT.CRE" | tr -d ' ')" = 00000c40 ] || { echo "check: RA#RODT.CRE kit is not Swashbuckler"; FAILED=1; }
[ "$(od -An -tu1 -j $((0x67)) -N1 "$OV/RA#RODT.CRE" | tr -d ' ')" -gt 70 ] || { echo "check: RA#RODT.CRE Open Locks not raised"; FAILED=1; }

# Proficiencies: no pip above the SWASHBUCKLER column of WEAPPROF.2DA (Short Bow
# and Single Weapon Style 1, Short Sword and Dagger 2, Two-Weapon Style 3).
(cd "$WORK" && "$WEIDU" --game . --out out --biff-get WEAPPROF.2DA) >"$WORK/biff.log" 2>&1
[ -s "$WORK/out/WEAPPROF.2DA" ] || { echo "check: could not extract WEAPPROF.2DA"; FAILED=1; }
python3 -I "$REPO_DIR/tools/tests/cre_fx.py" profs "$OV/RA#RODT.CRE" "$WORK/out/WEAPPROF.2DA" SWASHBUCKLER \
  || { echo "check: RA#RODT.CRE has a weapon proficiency above its kit limit"; FAILED=1; }
python3 -I "$REPO_DIR/tools/tests/cre_fx.py" fx "$OV/RA#RODT.CRE" > "$WORK/rodt.fx"
python3 -I "$REPO_DIR/tools/tests/cre_fx.py" spells "$OV/RA#RODT.CRE" > "$WORK/rodt.spells"
for want in '233 2 96 9' '233 1 114 9' '233 2 91 9' '233 1 105 9' '233 1 113 9'; do
  /usr/bin/grep -qx "$want" "$WORK/rodt.fx" || { echo "check: RA#RODT.CRE lacks proficiency effect '$want' (opcode pips proficiency timing)"; FAILED=1; }
done
# Swashbuckler kit bonuses of levels 1-21 (CLABTH04.2DA): AC +5, damage +4, THAC0 +4, Set Snare known and memorized 5 times.
for want in '0 5 0 9' '73 4 0 9' '278 4 0 9'; do
  [ "$(/usr/bin/grep -cx "$want" "$WORK/rodt.fx")" = 1 ] || { echo "check: RA#RODT.CRE must have exactly one kit effect '$want' (opcode value mode timing)"; FAILED=1; }
done
[ "$(/usr/bin/grep -cx 'known SPCL412 2' "$WORK/rodt.spells")" = 1 ] || { echo "check: RA#RODT.CRE does not know Set Snare (SPCL412, innate) once"; FAILED=1; }
[ "$(/usr/bin/grep -cx 'mem SPCL412' "$WORK/rodt.spells")" = 5 ] || { echo "check: RA#RODT.CRE does not have Set Snare memorized 5 times"; FAILED=1; }

# The Fate Spirit: a reply that sets RA#Summoned 1, offered only while he is
# neither in the party nor dead (and never asked for, not in the area).
if decomp FATESP.DLG; then
  python3 -I - "$WORK/out/FATESP.d" <<'PY' || { echo "check: FATESP.DLG has no RA#Summoned reply guarded by !InParty and !Dead of RA#ROD"; FAILED=1; }
import re, sys
text = open(sys.argv[1], encoding="latin-1").read()
ok = False
for m in re.finditer(r'IF ~([^~]*)~ THEN REPLY[^~]*?(?:~[^~]*~|#\d+|@\d+)?\s*(?:/\*.*?\*/)?\s*DO ~([^~]*)~', text, re.S):
    trig, act = m.group(1), m.group(2)
    if 'SetGlobal("RA#Summoned","GLOBAL",1)' in act and '!InParty("RA#ROD")' in trig \
       and '!Dead("RA#ROD")' in trig and 'Global("RA#Summoned","GLOBAL",0)' in trig:
        ok = True
sys.exit(0 if ok else 1)
PY
  # A dismissed Roderick (RA#Summoned 2, RA#KickedOut 1) is moved to the pocket plane.
  python3 -I - "$WORK/out/FATESP.d" <<'PY' || { echo "check: FATESP.DLG has no reply that moves a waiting RA#ROD to AR4500"; FAILED=1; }
import re, sys
text = open(sys.argv[1], encoding="latin-1").read()
ok = False
for m in re.finditer(r'IF ~([^~]*)~ THEN REPLY[^~]*?(?:~[^~]*~|#\d+|@\d+)?\s*(?:/\*.*?\*/)?\s*DO ~([^~]*)~', text, re.S):
    trig, act = m.group(1), m.group(2)
    if 'MoveGlobal("AR4500","RA#ROD",[1999.1218])' in act and 'Global("RA#Summoned","GLOBAL",2)' in trig \
       and 'Global("RA#KickedOut","GLOBAL",1)' in trig and '!Dead("RA#ROD")' in trig \
       and 'Global("RA#SpawnPlane","GLOBAL",0)' in trig \
       and '!InMyArea("RA#ROD")' in trig and '!InParty("RA#ROD")' in trig:
        ok = True
sys.exit(0 if ok else 1)
PY
fi

# The pocket plane: a block creates RA#RODT once he has been asked for, at the
# vanilla summoning point, and never twice.
if decomp AR4500.BCS; then
  B="$WORK/out/AR4500.baf"
  awk 'BEGIN{RS="\nEND"} /RA#Summoned/ {print; print "END"}' "$B" > "$WORK/ar4500.ra"
  has "$WORK/ar4500.ra" 'Global("RA#Summoned","GLOBAL",1)' "AR4500.BCS: no block keyed on RA#Summoned 1"
  has "$WORK/ar4500.ra" 'Global("RA#SpawnPlane","GLOBAL",0)' "AR4500.BCS: block can run twice (no RA#SpawnPlane guard)"
  has "$WORK/ar4500.ra" 'CreateCreature("RA#RODT",[1999.1218],S)' "AR4500.BCS: block does not create RA#RODT at the summoning point"
  has "$WORK/ar4500.ra" 'SetGlobal("RA#SpawnPlane","GLOBAL",1)' "AR4500.BCS: block does not set RA#SpawnPlane"
  # One block: the sword is dealt with by RA#ROD25.BCS, so AR4500 never names it.
  [ "$(/usr/bin/grep -c 'CreateCreature("RA#RODT"' "$B")" = 1 ] || { echo "check: AR4500.BCS must create RA#RODT in exactly one block"; FAILED=1; }
  [ "$(/usr/bin/grep -c 'Global("RA#SpawnPlane","GLOBAL",0)' "$B")" = 1 ] || { echo "check: AR4500.BCS: the RA#RODT block needs the RA#SpawnPlane 0 guard"; FAILED=1; }
  hasnot "$B" 'RA#LIE2' "AR4500.BCS must not name RA#LIE2 (RA#ROD25.BCS removes the duplicate)"
  if /usr/bin/grep -qi '^~IS_ISOLDE/IS_ISOLDE.TP2~' "$GAME_DIR/WeiDU.log" 2>/dev/null; then
    has "$B" 'IS#I2Summoned' "AR4500.BCS lost Isolde's block (IS_Isolde is installed)"
  fi
fi

# ToB dialogues and script.
for f in RA#R25P.DLG RA#R25J.DLG RA#R25B.DLG; do decomp "$f"; done
D="$WORK/out"
has "$D/RA#R25P.d" 'Global("RA#Summoned","GLOBAL",1)' "RA#R25P.d: no summoned greeting"
has "$D/RA#R25P.d" 'Global("RA#Met","GLOBAL",1)' "RA#R25P.d: greeting does not tell strangers from known"
has "$D/RA#R25P.d" 'Global("RA#Met","GLOBAL",0)' "RA#R25P.d: greeting has no stranger version"
has "$D/RA#R25P.d" 'SetGlobal("RA#Summoned","GLOBAL",2)' "RA#R25P.d: meeting him does not set RA#Summoned 2"
has "$D/RA#R25P.d" 'SetGlobal("RA#Met","GLOBAL",1)' "RA#R25P.d: meeting him does not set RA#Met"
has "$D/RA#R25P.d" 'JoinParty()' "RA#R25P.d: no JoinParty()"
has "$D/RA#R25P.d" '!Global("RA#SpawnPlane","GLOBAL",1)' "RA#R25P.d: Wait here is not withheld once RA#RODT exists"
has "$D/RA#R25P.d" 'SetGlobal("RA#KickedOut","GLOBAL",1)' "RA#R25P.d: waiting does not set RA#KickedOut"
has "$D/RA#R25P.d" 'SetGlobal("RA#KickedOut","GLOBAL",0)' "RA#R25P.d: joining does not clear RA#KickedOut"
has "$D/RA#R25P.d" 'MoveBetweenAreas("AR4500",[1999.1218],S)' "RA#R25P.d: no way to the pocket plane"
/usr/bin/grep -qE '^IF ~[^~]*!Global\("RA#Summoned","GLOBAL",1\)' "$D/RA#R25P.d" || { echo "check: RA#R25P.d: dismissal is not closed while the summoning greeting is due"; FAILED=1; }
[ "$(/usr/bin/grep -c '^IF ' "$D/RA#R25J.d")" = 1 ] || { echo "check: RA#R25J.d must hold exactly one (unreachable) state"; FAILED=1; }
has "$D/RA#R25J.d" 'False()' "RA#R25J.d: its only state is reachable"
[ "$(/usr/bin/grep -c '^IF ' "$D/RA#R25B.d")" = 1 ] || { echo "check: RA#R25B.d must hold exactly one (unreachable) state"; FAILED=1; }
has "$D/RA#R25B.d" 'False()' "RA#R25B.d: its only state is reachable"
if decomp RA#ROD25.BCS; then
  B="$WORK/out/RA#ROD25.baf"
  has "$B" 'SetGlobal("RA#Summoned","GLOBAL",2)' "RA#ROD25.BCS: a ToB party member is not marked RA#Summoned 2"
  has "$B" 'StartDialogNoSet(Player1)' "RA#ROD25.BCS: the summoned creature does not greet the player"
  has "$B" 'Global("RA#Summoned","GLOBAL",1)' "RA#ROD25.BCS: greeting is not keyed on RA#Summoned 1"
  # The Honest Lie is unique: the first block removes his copy when the party has one,
  # and lets the blocks below run (Continue).
  python3 -I "$REPO_DIR/tools/tests/baf_blocks.py" first "$B" 'Global("RA#Summoned","GLOBAL",1)' '!InParty(Myself)' 'HasItem("RA#LIE2",Myself)' 'OR(2)' 'PartyHasItem("RA#LIE2")' 'PartyHasItem("RA#LIE3")' 'DestroyItem("RA#LIE2")' 'Continue()' \
    || { echo "check: RA#ROD25.BCS: first block is not the duplicate-sword removal (RA#Summoned 1, !InParty, PartyHasItem RA#LIE2 or RA#LIE3, DestroyItem, Continue)"; FAILED=1; }
fi

exit $FAILED
