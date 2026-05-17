#!/bin/sh
set -eu

repo="${SPINEL_REPO:-https://github.com/matz/spinel.git}"
ref="${SPINEL_REF:-master}"
dest="${SPINEL_DIR:-vendor/spinel}"

if [ -x "$dest/spinel" ]; then
  echo "Spinel already available at $dest/spinel"
  exit 0
fi

mkdir -p "$(dirname "$dest")"

if [ -d "$dest/.git" ]; then
  echo "Updating Spinel in $dest"
  git -C "$dest" fetch --depth 1 origin "$ref"
  git -C "$dest" checkout FETCH_HEAD
else
  echo "Cloning Spinel into $dest"
  git clone --depth 1 "$repo" "$dest"
  git -C "$dest" fetch --depth 1 origin "$ref"
  git -C "$dest" checkout FETCH_HEAD
fi

if ! ruby -rprism -e 'exit 0' >/dev/null 2>&1 && [ ! -f "$dest/vendor/prism/include/prism.h" ]; then
  make -C "$dest" deps
fi

make -C "$dest" all

test -x "$dest/spinel"
echo "Spinel ready at $dest/spinel"
