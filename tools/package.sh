#!/bin/sh
# Build the two distributable zips in dist/, each with the mod folder (README,
# WALKTHROUGH and CROSSMOD inside it) and the setup launcher for its system:
#   RA_Roderick-VERSION-windows.zip  setup-RA_Roderick.exe (Windows WeiDU binary)
#   RA_Roderick-VERSION-macos.zip    setup-RA_Roderick (macOS WeiDU binary) and
#                                  setup-RA_Roderick.command (double-click)
# The binaries are copies of those in tools/weidu/.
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
(cd "$REPO_DIR" && git archive --format=tar HEAD RA_Roderick README.md WALKTHROUGH.md CROSSMOD.md Roderick.png) | tar -x -C "$STAGE"
mv "$STAGE/README.md" "$STAGE/WALKTHROUGH.md" "$STAGE/CROSSMOD.md" "$STAGE/Roderick.png" "$STAGE/RA_Roderick/"
cp "$REPO_DIR/tools/weidu/weidu" "$STAGE/setup-RA_Roderick"
cp "$REPO_DIR/tools/weidu/weidu.exe" "$STAGE/setup-RA_Roderick.exe"
cp "$REPO_DIR/tools/weidu/COPYING" "$STAGE/WeiDU-COPYING"
cat > "$STAGE/setup-RA_Roderick.command" <<'EOF'
#!/bin/sh
cd "$(dirname "$0")"
./setup-RA_Roderick
EOF
chmod +x "$STAGE/setup-RA_Roderick" "$STAGE/setup-RA_Roderick.command"

mkdir -p "$REPO_DIR/dist"
build() { # SYSTEM LAUNCHER...
  OUT="$REPO_DIR/dist/RA_Roderick-$VERSION-$1.zip"
  shift
  rm -f "$OUT"
  (cd "$STAGE" && zip -qr -X "$OUT" RA_Roderick WeiDU-COPYING "$@")
  echo "$OUT"
}
build windows setup-RA_Roderick.exe
build macos setup-RA_Roderick setup-RA_Roderick.command
