#!/bin/bash
set -euo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"
D="${1:?usage: variant-default.sh <device tree dir>}"
P="$HERE/prebuilt/default"

for f in "$P/Image.xz" "$P/dtbo.img" "$D/prebuilt"; do
  [ -e "$f" ] || { echo "missing: $f" >&2; exit 1; }
done

xz -t "$P/Image.xz"
xz -dc "$P/Image.xz" > "$D/prebuilt/Image"
cp "$P/dtbo.img" "$D/prebuilt/dtbo.img"
echo "kernel 4.14.200 applied to $D"
