#!/bin/sh
# Valida o catálogo compartilhado fora do Studio.
set -eu
cd "$(dirname "$0")/.."
LUAU=${LUAU:-/c/Users/andra/Desktop/HerosGotHuman/tools/luau/luau.exe}
OUT=$(mktemp -d)/nation_profiles_bundle.luau
{ echo "local Config = (function()"; cat src/shared/Config.luau; echo "end)()"
  echo "local WorldMap = (function()"; cat src/shared/WorldMap.luau; echo "end)()"
  echo "local CivData = (function()"; cat src/shared/CivData.luau; echo "end)()"
  echo "local Sim = (function()"; cat src/shared/Sim.luau; echo "end)()"
  echo "local NationProfiles = (function()"; cat src/shared/NationProfiles.luau; echo "end)()"
  echo "local Civ = (function()"; cat src/shared/Civ.luau; echo "end)()"
  cat tools/nation_profiles_test.luau; } > "$OUT"
"$LUAU" "$OUT"
