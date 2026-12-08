#!/bin/sh
# Build the distributable zip in dist/: the mod folder (with README, CROSSMOD, WALKTHROUGH and
# the portrait inside it) and the setup launchers for every system:
#   RA_Roderick-VERSION.zip
#     RA_Roderick/                 the mod
#     setup-RA_Roderick            macOS WeiDU binary
#     setup-RA_Roderick.command    macOS launcher (double-click)
#     setup-RA_Roderick.exe        Windows WeiDU binary
#     WeiDU-COPYING                WeiDU's GPL
# The binaries are copies of those in tools/weidu/. VERSION is read from the tp2.
#
# Linux players use their own WeiDU, renamed to setup-RA_Roderick. See README.md.
set -eu

REPO_DIR=$(cd "$(dirname "$0")/.." && pwd)
if [ -n "$(git -C "$REPO_DIR" status --porcelain --untracked-files=no)" ]; then
  echo "package.sh: commit your changes first (the zip is built from HEAD)" >&2
  exit 1
fi
VERSION=$(sed -n 's/^VERSION ~\(.*\)~/\1/p' "$REPO_DIR/RA_Roderick/RA_Roderick.tp2")
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT

# Committed files only (git archive), so nothing untracked such as .DS_Store
# ships. Commit before packaging.
(cd "$REPO_DIR" && git archive --format=tar HEAD RA_Roderick README.md CROSSMOD.md WALKTHROUGH.md Roderick.png) | tar -x -C "$STAGE"
mv "$STAGE/README.md" "$STAGE/CROSSMOD.md" "$STAGE/WALKTHROUGH.md" "$STAGE/Roderick.png" "$STAGE/RA_Roderick/"
cp "$REPO_DIR/tools/weidu/weidu" "$STAGE/setup-RA_Roderick"
cp "$REPO_DIR/tools/weidu/weidu.exe" "$STAGE/setup-RA_Roderick.exe"
cp "$REPO_DIR/tools/weidu/COPYING" "$STAGE/WeiDU-COPYING"
cat > "$STAGE/setup-RA_Roderick.command" <<'CMD'
#!/bin/sh
cd "$(dirname "$0")"
./setup-RA_Roderick
CMD
chmod +x "$STAGE/setup-RA_Roderick" "$STAGE/setup-RA_Roderick.command"

mkdir -p "$REPO_DIR/dist"
OUT="$REPO_DIR/dist/RA_Roderick-$VERSION.zip"
rm -f "$OUT"
(cd "$STAGE" && zip -qr -X "$OUT" RA_Roderick setup-RA_Roderick setup-RA_Roderick.command setup-RA_Roderick.exe WeiDU-COPYING)
echo "$OUT"
