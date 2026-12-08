#!/bin/sh
# Install, verify and uninstall RA_Roderick in a game folder, then leave the game
# as it was found, whether the run passes or fails.
#
# Usage: tools/tests/check-install.sh GAME_DIR EXPECT_FILE [CHECK_SCRIPT]
#
# CHECK_SCRIPT (optional) runs as `CHECK_SCRIPT GAME_DIR` while the mod is
# installed, after the file checks; it must only read the game folder. A
# non-zero exit fails the run (its output is shown).
#
# EXPECT_FILE lists one override/ file per line. A line "# patched: NAME" names
# a resource that the mod patches in place; its SHA-1 (or absence) must be the
# same before install and after uninstall. Exit 0 = pass; otherwise prints
# "FAIL: <reason>" and exits 1.
#
# Leaving the folder as found, on every exit after the first uninstall:
# - the mod is uninstalled, and lang/en_US/dialog.tlk is put back from the copy
#   saved after the first uninstall (WeiDU never removes strings on uninstall);
# - install leftovers (RA_Roderick/, setup-RA_Roderick, setup-RA_Roderick.debug,
#   weidu.conf, weidu_external/, WeiDU.log, an empty override/) that did not
#   exist at the start are removed; EET/, EET_end/, setup-EET_end,
#   setup-EET_end.debug and WeiDU-BGEE.log are never removed;
# - if the mod was installed at the start it is reinstalled from the current
#   repo; if that fails the script fails.
# If any of this fails the script says exactly what is left.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
EXPECT=${2:-}
CHECK=${3:-}
if [ -z "$GAME_DIR" ] || [ ! -f "$GAME_DIR/chitin.key" ] || [ ! -f "$EXPECT" ] ||
   { [ -n "$CHECK" ] && [ ! -x "$CHECK" ]; }; then
  echo "Usage: $0 GAME_DIR EXPECT_FILE [CHECK_SCRIPT]" >&2
  exit 2
fi
INSTALL="$REPO_DIR/tools/dev-install.sh"
OVERRIDE="$GAME_DIR/override"
TLK="$GAME_DIR/lang/en_US/dialog.tlk"
TMP_DIR=$(mktemp -d)
TLK_SAVE="$TMP_DIR/dialog.tlk"
TLK_SAVED=0

sha() { # SHA-1 of override/NAME, or "absent"
  if [ -f "$OVERRIDE/$1" ]; then shasum -a 1 "$OVERRIDE/$1" | cut -d' ' -f1; else echo absent; fi
}

WAS_INSTALLED=0
grep -qi '^~RA_RODERICK/RA_RODERICK.TP2~' "$GAME_DIR/WeiDU.log" 2>/dev/null && WAS_INSTALLED=1

# Install leftovers that are absent now; only these are removed at the end.
LEFTOVERS="RA_Roderick setup-RA_Roderick setup-RA_Roderick.debug weidu.conf weidu_external WeiDU.log"
# Never removed, whatever happens: other mods' files that the EET run touches
# (dev-install.sh uninstalls and reinstalls EET_end there) and the mods that
# share the game folder (Elara, Isolde, Testament).
NEVER_REMOVE="EET EET_end setup-EET_end setup-EET_end.debug WeiDU-BGEE.log ED_Elara setup-ED_Elara setup-ED_Elara.debug IS_Isolde setup-IS_Isolde setup-IS_Isolde.debug TD_Testament setup-TD_Testament setup-TD_Testament.debug"
never_remove() { # NAME -> 0 if NAME (any case) is in NEVER_REMOVE
  for n in $NEVER_REMOVE; do
    [ "$(echo "$1" | tr '[:upper:]' '[:lower:]')" = "$(echo "$n" | tr '[:upper:]' '[:lower:]')" ] && return 0
  done
  return 1
}
NEW_LEFTOVERS=""
for x in $LEFTOVERS; do
  never_remove "$x" && continue
  [ -e "$GAME_DIR/$x" ] || NEW_LEFTOVERS="$NEW_LEFTOVERS $x"
done
OVERRIDE_EXISTED=0
[ -d "$OVERRIDE" ] && OVERRIDE_EXISTED=1

# Put the folder back as found. Returns non-zero (after saying what is left)
# if any step fails.
cleanup() {
  ok=0
  if [ "$TLK_SAVED" = 1 ]; then
    "$INSTALL" "$GAME_DIR" uninstall >/dev/null 2>&1 ||
      { echo "LEFT: uninstall failed; RA_Roderick may still be installed"; ok=1; }
    if grep -qi '^~RA_RODERICK/RA_RODERICK.TP2~' "$GAME_DIR/WeiDU.log" 2>/dev/null; then
      echo "LEFT: WeiDU.log still lists RA_Roderick"; ok=1
    fi
    if cp "$TLK_SAVE" "$TLK" && chmod "$TLK_MODE" "$TLK"; then :; else
      echo "LEFT: dialog.tlk not restored; the original is at $TLK_SAVE"; ok=1
    fi
  fi
  if [ "$WAS_INSTALLED" = 0 ] && [ "$ok" = 0 ]; then
    for x in $NEW_LEFTOVERS; do never_remove "$x" || rm -rf "$GAME_DIR/$x"; done
    if [ "$OVERRIDE_EXISTED" = 0 ] && [ -d "$OVERRIDE" ]; then
      rmdir "$OVERRIDE" 2>/dev/null ||
        { echo "LEFT: override/ is not empty: $(ls "$OVERRIDE" | tr '\n' ' ')"; ok=1; }
    fi
  fi
  if [ "$WAS_INSTALLED" = 1 ] && [ "$ok" = 0 ]; then
    if "$INSTALL" "$GAME_DIR" reinstall >/dev/null 2>&1; then
      echo "restored: RA_Roderick reinstalled"
    else
      echo "LEFT: could not reinstall RA_Roderick to restore the game folder"; ok=1
    fi
  fi
  [ "$ok" = 0 ] && rm -rf "$TMP_DIR"
  return $ok
}
fail() { echo "FAIL: $1"; cleanup; exit 1; }

FILES=$(grep -v '^#' "$EXPECT" | grep -v '^$')
PATCHED=$(sed -n 's/^# patched: *//p' "$EXPECT")

# 1. Clean baseline (uninstall if present), then record checksums.
"$INSTALL" "$GAME_DIR" uninstall >/dev/null 2>&1 || fail "initial uninstall failed"
BEFORE=$(for p in $PATCHED; do echo "$p $(sha "$p")"; done)
TLK_MODE=$(stat -f '%Lp' "$TLK")
cp -p "$TLK" "$TLK_SAVE" || fail "could not save dialog.tlk"
TLK_SAVED=1

# 2. Install, check every expected file exists, run the optional check script.
"$INSTALL" "$GAME_DIR" install >/dev/null 2>&1 || fail "install failed"
for f in $FILES; do
  [ -f "$OVERRIDE/$f" ] || fail "missing after install: override/$f"
done
grep -qi '^~RA_RODERICK/RA_RODERICK.TP2~' "$GAME_DIR/WeiDU.log" || fail "WeiDU.log has no RA_Roderick entry"
if [ -n "$CHECK" ]; then
  "$CHECK" "$GAME_DIR" || fail "check script failed: $CHECK"
fi

# 3. Uninstall: nothing created remains, patched files are back to their original checksum.
"$INSTALL" "$GAME_DIR" uninstall >/dev/null 2>&1 || fail "uninstall failed"
for f in $FILES; do
  case " $(echo $PATCHED) " in *" $f "*) continue ;; esac
  [ ! -e "$OVERRIDE/$f" ] || fail "left behind after uninstall: override/$f"
done
AFTER=$(for p in $PATCHED; do echo "$p $(sha "$p")"; done)
if [ "$BEFORE" != "$AFTER" ]; then
  echo "before:"; echo "$BEFORE"; echo "after:"; echo "$AFTER"
  fail "patched files differ after uninstall"
fi

# 4. Put the folder back as found (dialog.tlk, leftovers, reinstall).
cleanup || { echo "FAIL: could not restore the game folder (see LEFT lines)"; exit 1; }
echo "PASS: $(echo "$FILES" | wc -l | tr -d ' ') files installed and removed, $(echo "$PATCHED" | wc -w | tr -d ' ') patched files restored"
