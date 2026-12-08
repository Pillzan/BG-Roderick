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

# Assertions are added by later tasks.
# Component 2 installs the same SoA content as component 0 (lib/bg2.tpa): the
# structural checks of tools/tests/bg2-checks.sh apply as they are. They find the
# decompiler and the game files through GAME_DIR, as this script does.
sh "$REPO_DIR/tools/tests/bg2-checks.sh" "$GAME_DIR" || FAILED=1

exit $FAILED
