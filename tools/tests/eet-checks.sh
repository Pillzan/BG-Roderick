#!/bin/sh
# Structural checks of the installed EET component 2, run by check-install.sh
# while the mod is installed:
#
#   tools/tests/check-install.sh GAME_DIR tools/tests/eet-files.txt tools/tests/eet-checks.sh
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
[ -f "$GAME_DIR/EET/EET.tp2" ] || { echo "check: $GAME_DIR is not an EET game (no EET/EET.tp2)"; exit 1; }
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

decomp() { # NAME.EXT in override -> $WORK/out/NAME.d or NAME.baf
  (cd "$WORK" && "$WEIDU" --game . --use-lang en_US --out out "$OV/$1") >"$WORK/decomp.log" 2>&1
  case "$1" in
    *.DLG) want="$WORK/out/${1%.DLG}.d" ;;
    *) want="$WORK/out/${1%.BCS}.baf" ;;
  esac
  [ -s "$want" ] || { echo "check: could not decompile $1"; FAILED=1; return 1; }
}
BLK="python3 -I $REPO_DIR/tools/tests/baf_blocks.py"
EET_END=0
/usr/bin/grep -qi '^~EET_END/EET_END.TP2~' "$GAME_DIR/WeiDU.log" 2>/dev/null && EET_END=1

# Component 2 installs the same SoA content as component 0 (lib/bg2.tpa): the
# structural checks of tools/tests/bg2-checks.sh apply as they are. They find the
# decompiler and the game files through GAME_DIR, as this script does.
sh "$REPO_DIR/tools/tests/bg2-checks.sh" "$GAME_DIR" || FAILED=1

# ----------------------------------------------------------------------------
# Task 5: NPC tables, ToB on EET, pocket plane.
# EET's tables: PDIALOG (POST JOIN DREAM 25POST 25JOIN 25DREAM 25OVERRIDE) and
# 25DIALOG (POST JOIN DREAM, no override column), INTERDIA (FILE 25FILE) and
# 25BANTER (FILE). One row each, key RA#ROD; no BG1 or SoD rows are written by
# the mod. Before EET_end the rows are the ones the mod writes; EET_end merges
# the join files of one row key into the first (RA#RODJ), so the 25DIALOG join
# column then names RA#RODJ.
# ----------------------------------------------------------------------------
row() { # TABLE REGEX DESCRIPTION: exactly one RA#ROD row, matching REGEX
  [ "$(/usr/bin/grep -cE '^RA#ROD[[:space:]]' "$OV/$1")" = 1 ] || { echo "check: $1 must have exactly one RA#ROD row"; FAILED=1; return; }
  /usr/bin/grep -qE "^RA#ROD[[:space:]]+$2([[:space:]]|\$)" "$OV/$1" || { echo "check: $1 row is not $3"; FAILED=1; }
}
row PDIALOG.2DA 'RA#RODP[[:space:]]+RA#RODJ[[:space:]]+RA#RODD' 'RA#ROD RA#RODP RA#RODJ RA#RODD'
if [ "$EET_END" = 1 ]; then
  row 25DIALOG.2DA 'RA#R25P[[:space:]]+RA#RODJ[[:space:]]+RA#RODD' 'RA#ROD RA#R25P RA#RODJ RA#RODD (EET_end has merged RA#R25J into RA#RODJ)'
else
  row 25DIALOG.2DA 'RA#R25P[[:space:]]+RA#R25J[[:space:]]+RA#RODD' 'RA#ROD RA#R25P RA#R25J RA#RODD'
fi
row INTERDIA.2DA 'RA#RODB' 'RA#ROD RA#RODB'
row 25BANTER.2DA 'RA#R25B' 'RA#ROD RA#R25B'
# The 25 columns of PDIALOG stay empty (no ToB override column to rely on in 25DIALOG).
/usr/bin/grep -qE '^RA#ROD[[:space:]]+RA#RODP[[:space:]]+RA#RODJ[[:space:]]+RA#RODD[[:space:]]+RA#R25' "$OV/PDIALOG.2DA" \
  && { echo "check: PDIALOG.2DA row must not carry ToB columns on EET (25DIALOG.2DA holds them)"; FAILED=1; }

# Every file the rows name exists in override/ (RA#RODJ.DLG after EET_end holds
# RA#R25J's states too).
for f in RA#RODP.DLG RA#RODJ.DLG RA#RODB.DLG RA#R25P.DLG RA#R25J.DLG RA#R25B.DLG RA#RODD.BCS RA#ROD25.BCS RA#RODT.CRE; do
  [ -f "$OV/$f" ] || { echo "check: override/$f is missing"; FAILED=1; }
done

# The switch on top of RA#ROD.BCS: in ToB (CHAPTER above SoA's 7, which is 19 on
# EET) he gets his ToB override script, in the party also his ToB joined
# dialogue, out of it his ToB post dialogue (the one that greets a summoned or
# moved Roderick).
if decomp RA#ROD.BCS; then
  B="$WORK/out/RA#ROD.baf"
  JOINDLG=RA#R25J   # EET_end rewrites a reference to a merged join file (RA#R25J into RA#RODJ), scripts included
  [ "$EET_END" = 1 ] && JOINDLG=RA#RODJ
  $BLK nth 1 "$B" 'GlobalGT("CHAPTER","GLOBAL",19)' 'InParty(Myself)' "SetDialogue(\"$JOINDLG\")" 'ChangeAIScript("RA#ROD25",OVERRIDE)' \
    || { echo "check: RA#ROD.BCS block 1 is not the ToB switch for a party member"; FAILED=1; }
  $BLK nth 2 "$B" 'GlobalGT("CHAPTER","GLOBAL",19)' '!InParty(Myself)' 'SetDialogue("RA#R25P")' 'ChangeAIScript("RA#ROD25",OVERRIDE)' \
    || { echo "check: RA#ROD.BCS block 2 is not the ToB switch for a Roderick outside the party"; FAILED=1; }
fi

# The ToB script: XP floor of EET's XP_ToB (2500000) for a Roderick carried over
# or moved from SoA, once; and the duplicate-sword block still first among the
# summoned-greeting blocks.
if decomp RA#ROD25.BCS; then
  B="$WORK/out/RA#ROD25.baf"
  $BLK nth 1 "$B" 'Global("RA#EETTobXP","LOCALS",0)' 'InParty(Myself)' 'XPLT(Myself,2500000)' 'SetGlobal("RA#EETTobXP","LOCALS",1)' 'ChangeStat(Myself,XP,2500000,SET)' 'Continue()' \
    || { echo "check: RA#ROD25.BCS block 1 is not the ToB XP floor"; FAILED=1; }
  $BLK any "$B" 'PartyHasItem("RA#LIE2")' 'PartyHasItem("RA#LIE3")' 'DestroyItem("RA#LIE2")' 'Continue()' \
    || { echo "check: RA#ROD25.BCS lost the duplicate-sword block"; FAILED=1; }
fi

# The Fate Spirit: a reply that sets RA#Summoned 1 (alive, not in the party, not
# in her area, never asked; offered whether or not he was ever created: the
# pocket plane moves the one that exists or creates RA#RODT), a reply for the dead
# (state 10, nothing set), and the move of a waiting ToB Roderick.
if decomp FATESP.DLG; then
  python3 -I - "$WORK/out/FATESP.d" <<'PY' || { echo "check: FATESP.DLG lacks the RA#ROD replies (summon, dead, move)"; FAILED=1; }
import re, sys
text = open(sys.argv[1], encoding="latin-1").read()
reps = [(m.group(1), m.group(2) or "", m.group(3)) for m in re.finditer(
    r'IF ~([^~]*)~ THEN REPLY[^~]*?(?:~[^~]*~|#\d+|@\d+)?\s*(?:/\*.*?\*/)?\s*(?:DO ~([^~]*)~)?\s*GOTO (\d+)', text, re.S)]
summon = any('SetGlobal("RA#Summoned","GLOBAL",1)' in a and g == "8" and '!InParty("RA#ROD")' in t
             and '!Dead("RA#ROD")' in t and '!InMyArea("RA#ROD")' in t and 'Global("RA#Summoned","GLOBAL",0)' in t
             for t, a, g in reps)
dead = any(g == "10" and 'Dead("RA#ROD")' in t and '!Dead' not in t and 'Global("RA#Summoned","GLOBAL",0)' in t and not a for t, a, g in reps)
move = any('MoveGlobal("AR4500","RA#ROD",[1939.1218])' in a and 'Global("RA#Summoned","GLOBAL",2)' in t
           and 'Global("RA#KickedOut","GLOBAL",1)' in t and '!Dead("RA#ROD")' in t and '!InParty("RA#ROD")' in t for t, a, g in reps)
sys.exit(0 if summon and dead and move else 1)
PY
fi

# Dismissed ToB Roderick's "pocket plane" choice goes to his EET point too.
if decomp RA#R25P.DLG; then
  has "$WORK/out/RA#R25P.d" 'MoveBetweenAreas("AR4500",[1939.1218],S)' "RA#R25P.d: the way to the pocket plane is not his EET point"
fi

# The pocket plane, on EET. [1939.1218] is 60 px west of Elara's point (1999) and
# 120 px west of Isolde's (2059): open ground, 2 actors in the area, none near.
#   moved:     asked for, he was in the party once (BeenInParty), alive, not in
#              the party: MoveGlobal from wherever he is, once (RA#SpawnPlane)
#   stranger:  asked for, never joined (a never-recruited Docks spawn is not global): RA#RODT is created, once
#   lost:      moved but never arrived within 15 s: RA#RODT is created instead
if decomp AR4500.BCS; then
  B="$WORK/out/AR4500.baf"
  P='[1939.1218]'
  $BLK any "$B" 'Global("RA#Summoned","GLOBAL",1)' 'Global("RA#SpawnPlane","GLOBAL",0)' 'BeenInParty("RA#ROD")' '!Dead("RA#ROD")' '!InParty("RA#ROD")' \
      'SetGlobal("RA#SpawnPlane","GLOBAL",1)' 'SetGlobal("RA#EETTobMoved","GLOBAL",1)' "MoveGlobal(\"AR4500\",\"RA#ROD\",$P)" 'RealSetGlobalTimer("RA#EETTobLostTimer","GLOBAL",' \
    || { echo "check: AR4500.BCS has no block that moves an existing RA#ROD here (once, with a lost timer)"; FAILED=1; }
  $BLK any "$B" 'Global("RA#Summoned","GLOBAL",1)' 'Global("RA#SpawnPlane","GLOBAL",0)' '!BeenInParty("RA#ROD")' '!Dead("RA#ROD")' \
      'SetGlobal("RA#SpawnPlane","GLOBAL",1)' "CreateCreature(\"RA#RODT\",$P,S)" \
    || { echo "check: AR4500.BCS has no block that creates RA#RODT for a Roderick who was never created"; FAILED=1; }
  $BLK any "$B" 'Global("RA#EETTobMoved","GLOBAL",1)' 'RealGlobalTimerExpired("RA#EETTobLostTimer","GLOBAL")' '!AreaCheckObject("AR4500","RA#ROD")' '!Dead("RA#ROD")' '!InParty("RA#ROD")' \
      'SetGlobal("RA#EETTobMoved","GLOBAL",4)' "CreateCreature(\"RA#RODT\",$P,S)" \
    || { echo "check: AR4500.BCS has no block that creates RA#RODT when the moved one never arrived"; FAILED=1; }
  [ "$(/usr/bin/grep -c 'CreateCreature("RA#RODT"' "$B")" = 2 ] || { echo "check: AR4500.BCS must create RA#RODT in exactly two blocks (never created, lost)"; FAILED=1; }
  hasnot "$B" 'RA#LIE2' "AR4500.BCS must not name RA#LIE2"
  # No area test on the move: he may be anywhere (dismissed in SoA, waiting).
  [ "$($BLK count "$B" 'MoveGlobal("AR4500","RA#ROD"' 'AreaCheck(')" = 0 ] || { echo "check: AR4500.BCS: the move is tied to an area"; FAILED=1; }
  for dv in ED#ELARA IS#ISOL; do
    if /usr/bin/grep -qi "^~${dv%%#*}_" "$GAME_DIR/WeiDU.log" 2>/dev/null; then
      has "$B" "$dv" "AR4500.BCS lost the blocks of the mod that uses $dv"
    fi
  done
fi

# The quest on EET: chapter numbers are SoA's plus 12 (start from CHAPTER above 13,
# paused in 16 and 17), and Voss's block is in AR0313 under its BG2 name.
if decomp RA#ROD.BCS; then
  $BLK any "$WORK/out/RA#ROD.baf" 'Global("RA#PoF","GLOBAL",0)' 'GlobalGT("CHAPTER","GLOBAL",13)' '!Global("CHAPTER","GLOBAL",16)' '!Global("CHAPTER","GLOBAL",17)' 'StartDialogNoSet(Player1)' \
    || { echo "check: RA#ROD.BCS: the quest start block does not use the EET chapters 13/16/17"; FAILED=1; }
fi
if decomp AR0313.BCS; then
  $BLK any "$WORK/out/AR0313.baf" 'Global("RA#PoF","GLOBAL",1)' 'CreateCreature("RA#VOSS",' '!Global("CHAPTER","GLOBAL",16)' '!Global("CHAPTER","GLOBAL",17)' \
    || { echo "check: AR0313.BCS: the Voss block does not use the EET chapters 16/17"; FAILED=1; }
fi
# Step 3: the smuggler tiers switch at EET chapter 18 (Chapter 6), the pause is 16/17, and the
# Docks keep their BG2 name (AR0300), where the blocks are.
if decomp AR0300.BCS; then
  $BLK any "$WORK/out/AR0300.baf" 'CreateCreature("RA#SMUG1",' 'GlobalLT("CHAPTER","GLOBAL",18)' '!Global("CHAPTER","GLOBAL",16)' '!Global("CHAPTER","GLOBAL",17)' 'Global("RA#PoF","GLOBAL",2)' \
    || { echo "check: AR0300.BCS: the tier-0 smuggler block does not use the EET chapters 18/16/17"; FAILED=1; }
  $BLK any "$WORK/out/AR0300.baf" 'CreateCreature("RA#SMUB1",' 'GlobalGT("CHAPTER","GLOBAL",17)' '!Global("CHAPTER","GLOBAL",16)' '!Global("CHAPTER","GLOBAL",17)' 'Global("RA#PoF","GLOBAL",2)' \
    || { echo "check: AR0300.BCS: the tier-1 smuggler block does not use the EET chapters 18/16/17"; FAILED=1; }
fi

# Step 4: Tomas is created in the Temple of Ilmater (AR0408 keeps its BG2 name); the pause is 16/17.
if decomp AR0408.BCS; then
  $BLK any "$WORK/out/AR0408.baf" 'CreateCreature("RA#TOMAS",' 'GlobalGT("RA#PoF","GLOBAL",3)' 'GlobalLT("RA#PoF","GLOBAL",8)' '!Global("CHAPTER","GLOBAL",16)' '!Global("CHAPTER","GLOBAL",17)' \
    || { echo "check: AR0408.BCS: the Tomas block does not use the EET chapters 16/17"; FAILED=1; }
fi
if decomp RA#TOMAS.DLG; then
  /usr/bin/grep -qF '!Global("CHAPTER","GLOBAL",16)' "$WORK/out/RA#TOMAS.d" && /usr/bin/grep -qF '!Global("CHAPTER","GLOBAL",17)' "$WORK/out/RA#TOMAS.d" \
    || { echo "check: RA#TOMAS.d: the first meeting does not use the EET chapters 16/17"; FAILED=1; }
fi

# Step 5: Vandermere's house keeps its BG2 names (AR0527, AR0528, AR0500); the tiers switch at chapter 18, the pause is 16/17.
if decomp AR0527.BCS; then
  $BLK any "$WORK/out/AR0527.baf" 'CreateCreature("RA#VGRD1",' 'GlobalLT("CHAPTER","GLOBAL",18)' '!Global("CHAPTER","GLOBAL",16)' '!Global("CHAPTER","GLOBAL",17)' 'Global("RA#PoF","GLOBAL",5)' \
    || { echo "check: AR0527.BCS: the tier-0 guard block does not use the EET chapters 18/16/17"; FAILED=1; }
  $BLK any "$WORK/out/AR0527.baf" 'CreateCreature("RA#VGRB1",' 'GlobalGT("CHAPTER","GLOBAL",17)' '!Global("CHAPTER","GLOBAL",16)' '!Global("CHAPTER","GLOBAL",17)' 'Global("RA#PoF","GLOBAL",5)' \
    || { echo "check: AR0527.BCS: the tier-1 guard block does not use the EET chapters 18/16/17"; FAILED=1; }
fi
if decomp AR0528.BCS; then
  $BLK any "$WORK/out/AR0528.baf" 'CreateCreature("RA#VANDR",' '!Global("CHAPTER","GLOBAL",16)' '!Global("CHAPTER","GLOBAL",17)' 'Global("RA#PoF","GLOBAL",5)' \
    || { echo "check: AR0528.BCS: the Vandermere block does not use the EET chapters 16/17"; FAILED=1; }
fi
if decomp AR0500.BCS; then
  $BLK any "$WORK/out/AR0500.baf" 'Global("RA#PoFHouseNote","GLOBAL",0)' '!Global("CHAPTER","GLOBAL",16)' '!Global("CHAPTER","GLOBAL",17)' \
    || { echo "check: AR0500.BCS: the house's map note does not use the EET chapters 16/17"; FAILED=1; }
fi
if decomp RA#VANDR.DLG; then
  /usr/bin/grep -qF '!Global("CHAPTER","GLOBAL",16)' "$WORK/out/RA#VANDR.d" && /usr/bin/grep -qF '!Global("CHAPTER","GLOBAL",17)' "$WORK/out/RA#VANDR.d" \
    || { echo "check: RA#VANDR.d: the first meeting does not use the EET chapters 16/17"; FAILED=1; }
fi
if decomp RA#ROD.BCS; then
  $BLK any "$WORK/out/RA#ROD.baf" 'Global("RA#PoF","GLOBAL",5)' 'Dead("RA#VANDR")' 'SetGlobal("RA#PoF","GLOBAL",6)' '!Global("CHAPTER","GLOBAL",16)' '!Global("CHAPTER","GLOBAL",17)' \
    || { echo "check: RA#ROD.BCS: the Vandermere-dead block does not use the EET chapters 16/17"; FAILED=1; }
  $BLK any "$WORK/out/RA#ROD.baf" 'Global("RA#PoF","GLOBAL",6)' 'Global("RA#PoFCaptOut","GLOBAL",1)' 'SetGlobal("RA#PoF","GLOBAL",7)' '!Global("CHAPTER","GLOBAL",16)' '!Global("CHAPTER","GLOBAL",17)' \
    || { echo "check: RA#ROD.BCS: the RA#PoF 7 block does not use the EET chapters 16/17"; FAILED=1; }
fi

# Step 6 and the reward on EET: the closing talks and the fallbacks use the EET chapters 16/17 (the sword
# is the same file, RA#LIE3, restricted to RA#ROD).
if decomp RA#ROD.BCS; then
  $BLK any "$WORK/out/RA#ROD.baf" 'Global("RA#PoF","GLOBAL",7)' 'Dead("RA#TOMAS")' 'SetGlobal("RA#PoF","GLOBAL",8)' '!Global("CHAPTER","GLOBAL",16)' '!Global("CHAPTER","GLOBAL",17)' \
    || { echo "check: RA#ROD.BCS: the Tomas-dead block (RA#PoF 7) does not use the EET chapters 16/17"; FAILED=1; }
  $BLK any "$WORK/out/RA#ROD.baf" 'Global("RA#PoF","GLOBAL",8)' 'Dead("RA#VOSS")' 'SetGlobal("RA#PoF","GLOBAL",9)' '!Global("CHAPTER","GLOBAL",16)' '!Global("CHAPTER","GLOBAL",17)' \
    || { echo "check: RA#ROD.BCS: the Voss-dead block (RA#PoF 8) does not use the EET chapters 16/17"; FAILED=1; }
fi
if decomp RA#TOMAS.DLG; then
  /usr/bin/grep -qF 'Global("RA#PoF","GLOBAL",7)' "$WORK/out/RA#TOMAS.d" && /usr/bin/grep -qF 'IsValidForPartyDialogue("RA#ROD")' "$WORK/out/RA#TOMAS.d" \
    || { echo "check: RA#TOMAS.d: the closing state (RA#PoF 7) is missing"; FAILED=1; }
fi
if decomp RA#VOSS.DLG; then
  /usr/bin/grep -qF '!Global("CHAPTER","GLOBAL",16)' "$WORK/out/RA#VOSS.d" && /usr/bin/grep -qF '!Global("CHAPTER","GLOBAL",17)' "$WORK/out/RA#VOSS.d" \
    || { echo "check: RA#VOSS.d: the first meeting and the reward do not use the EET chapters 16/17"; FAILED=1; }
  [ "$(/usr/bin/grep -c 'GiveItemCreate("RA#LIE3","RA#ROD",1,0,0)' "$WORK/out/RA#VOSS.d")" = 1 ] \
    || { echo "check: RA#VOSS.d: the reward does not give RA#LIE3 to RA#ROD exactly once"; FAILED=1; }
fi

exit $FAILED
