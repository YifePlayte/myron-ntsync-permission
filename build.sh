#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p dist
VERSION="$(sed -n 's/^version=//p' module.prop)"
OUT="dist/NTSync-Permission-myron-${VERSION}.zip"
rm -f "$OUT"
zip -q -r "$OUT" module.prop post-fs-data.sh service.sh sepolicy.rule
echo "$OUT"
