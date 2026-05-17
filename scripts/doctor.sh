#!/bin/sh
set -eu

cd "$(dirname "$0")/.."

spinel="${SPINEL:-vendor/spinel/spinel}"

ruby bin/spanim doctor --backend headless --spinel "$spinel"

if pkg-config --exists raylib 2>/dev/null; then
  ruby bin/spanim doctor --backend raylib --spinel "$spinel"
else
  echo "raylib: pkg-config raylib not found; raylib backend check skipped"
fi
