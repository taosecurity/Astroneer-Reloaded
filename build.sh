#!/usr/bin/env bash
# Builds the Astroneer Reloaded release with sf-mod-build (https://github.com/taosecurity/sf-mod-build; the project
# file is sfmod.json): it compiles src\ with the Creation Kit's Papyrus compiler (without -optimize, which matches the
# build that was tested in game, and never -release), copies the plugin from records\, packs the scripts and Aria's
# voice into "AstroneerReloaded - Main.ba2" (stored uncompressed, like the game's own voice archives), writes
# out\AstroneerReloaded-<version>.zip and runs sf-mod-check's release check on it when sf-mod-check is found.
#
# Needs the Starfield Creation Kit (Steam), which installs Tools\Archive2, Tools\Papyrus Compiler and
# Tools\ContentResources.zip (the game's script sources), and sf-mod-build. Everything is written under out\, which
# git ignores. Don't commit or share anything sf-mod-build unpacks from ContentResources.zip: those are Bethesda's
# scripts.
#
# Usage (Git Bash):  ./build.sh [<version>]     The version lives in sfmod.json; an argument must match it.
#   SF_MOD_BUILD=<sf-mod-build.exe>   use this sf-mod-build (otherwise the pinned PMT copy, then sf-mod-build on PATH)
#   SF_MOD_CHECK=<sf-mod-check.exe>   use this checker (otherwise the pinned PMT copy, then sf-mod-check on PATH)
#   GAME_DIR=<Starfield folder>       when Starfield isn't in the default Steam folder
set -euo pipefail
cd "$(dirname "$0")"
TOOLS="${HOUSE_TOOLS:-../tools}"   # optional house tools beside this repo
P="AstroneerReloaded"
cmp -s README.md FEATURES-AstroneerReloaded.md || { echo "ERROR: README.md must be an exact copy of FEATURES-AstroneerReloaded.md (cp FEATURES-AstroneerReloaded.md README.md)"; exit 1; }

VERSION=$(sed -n 's/^ *"version": *"\([0-9.]*\)".*/\1/p' sfmod.json | head -1)
[ -n "$VERSION" ] || { echo "sfmod.json has no version"; exit 1; }
[ -z "${1:-}" ] || [ "$1" = "$VERSION" ] || { echo "sfmod.json says $VERSION, not $1: change the version there"; exit 1; }

pmt() { [ -f "$TOOLS/pmt/pmt_get.py" ] && python -I "$TOOLS/pmt/pmt_get.py" "$1"; }
SMB="${SF_MOD_BUILD:-$(pmt sf-mod-build || command -v sf-mod-build || true)}"
[ -n "$SMB" ] || { echo "sf-mod-build not found: install it (see its README) or set SF_MOD_BUILD"; exit 1; }
SFMC="${SF_MOD_CHECK:-$(pmt sf-mod-check || command -v sf-mod-check || true)}"
GAME=()
[ -z "${GAME_DIR:-}" ] || GAME=(--game "$GAME_DIR")
CHECKER=()
[ -z "$SFMC" ] || CHECKER=(--checker "$SFMC")

echo "== Aria's voice"
rm -rf out/assets; mkdir -p out/assets/Sound/Voice
cp -r "sound/voice/$P.esm" out/assets/Sound/Voice/

"$SMB" build ${GAME[@]+"${GAME[@]}"} ${CHECKER[@]+"${CHECKER[@]}"} --log out/sf-mod-build.log
ZIP="out/AstroneerReloaded-$VERSION.zip"

if [ -f "$TOOLS/package-check.py" ]; then
  echo "== House checks"
  python -I "$TOOLS/split_zip.py" "$ZIP"
  rm -rf out/check; mkdir -p out/check
  cp "out/dist/$P.esm" out/check/; cp -r out/stage/Scripts out/assets/Sound out/check/
  python -I "$TOOLS/package-check.py" --plugin "out/dist/$P.esm" --data out/check --ba2 "out/dist/$P - Main.ba2" --zip "$ZIP"
fi
echo "Release: $ZIP"
