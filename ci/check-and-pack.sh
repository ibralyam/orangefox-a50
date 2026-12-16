#!/bin/bash
set -euo pipefail

OUT="${1:?usage: check-and-pack.sh <out dir> <dist dir> <name suffix> <kernel version>}"
DIST="${2:?dist dir}"
SUF="${3:-}"
KVER="${4:?kernel version}"
MAX_RAW="${MAX_RAW:-67108864}"
R="$OUT/recovery/root"
FAIL=0

[ -d "$R" ] || { echo "::error::no ramdisk dir at $R"; exit 1; }
need() { if [ -e "$R/$1" ] || [ -L "$R/$1" ]; then echo "ok   $1"; else echo "::error::missing in ramdisk: $1"; FAIL=1; fi; }
warn() { if [ -e "$R/$1" ] || [ -L "$R/$1" ]; then echo "ok   $1"; else echo "::warning::not in ramdisk: $1"; fi; }

need system/bin/twrp_applet
need system/etc/recovery.fstab.lp
need system/etc/twrp.flags.lp
need init.recovery.exynos9610.rc
warn system/bin/lpdump
warn system/bin/lptools

grep -qF "twrp_applet lpsel" "$R/init.recovery.exynos9610.rc" && echo "ok   rc: lpsel" || { echo "::error::rc line missing: lpsel"; FAIL=1; }
grep -qF "setprop ro.ibralyam.twrp.hybrid 1" "$R/init.recovery.exynos9610.rc" && echo "ok   rc: marker prop" || { echo "::error::rc line missing: marker prop"; FAIL=1; }
grep -q 'logical' "$R/system/etc/recovery.fstab.lp" && echo "ok   logical in recovery.fstab.lp" || { echo "::error::logical missing in recovery.fstab.lp"; FAIL=1; }
if grep -q 'logical' "$R/system/etc/recovery.fstab"; then echo "::error::logical must not be in the default recovery.fstab"; FAIL=1; else echo "ok   default recovery.fstab is plain"; fi
grep -q 'ro.boot.dynamic_partitions=true' "$R/prop.default" && echo "ok   dynamic_partitions=true" || { echo "::warning::dynamic_partitions is not true in prop.default"; }

REC=$(find "$R" -type f -name recovery \( -path '*/sbin/*' -o -path '*/system/bin/*' \) | head -1)
[ -n "$REC" ] || { echo "::error::recovery binary not found"; exit 1; }
VER=$(grep -aoE 'R12\.[0-9]+(_[0-9]+)?' "$REC" | head -1 || true)
if [ -n "$VER" ]; then echo "ok   OrangeFox version $VER"; else echo "::error::no R12.x string in the recovery binary"; FAIL=1; VER=unknown; fi
if grep -aq 'Unofficial @ibralyam' "$REC"; then echo "ok   maintainer text in the recovery binary"; else echo "::warning::maintainer text not found in the recovery binary"; fi

IMG=$(ls "$OUT"/OrangeFox*.img 2>/dev/null | head -1 || true)
ZIP=$(ls "$OUT"/OrangeFox*.zip 2>/dev/null | head -1 || true)
if [ -n "$ZIP" ]; then
  if unzip -p "$ZIP" META-INF/com/google/android/update-binary 2>/dev/null | grep -aq 'Unofficial: @ibralyam'; then echo "ok   installer banner in the zip"; else echo "::warning::installer banner not found in the zip"; fi
fi
[ -n "$IMG" ] || { echo "::error::no OrangeFox image in $OUT"; FAIL=1; }
if [ -n "$IMG" ]; then
  SZ=$(stat -c %s "$IMG")
  echo "image = $SZ bytes, limit = $MAX_RAW"
  [ "$SZ" -le "$MAX_RAW" ] || { echo "::error::image is bigger than $MAX_RAW"; FAIL=1; }
  [ "$(head -c 8 "$IMG")" = "ANDROID!" ] || { echo "::error::not a boot image"; FAIL=1; }
  grep -aq "Linux version $KVER" "$IMG" && echo "ok   kernel $KVER in image" || { echo "::error::kernel $KVER not found in image"; FAIL=1; }
fi
[ "$FAIL" = 0 ] || exit 1

rm -rf "$DIST"; mkdir -p "$DIST"
BASE="OrangeFox_A50_${VER}${SUF}"
cp "$IMG" "$DIST/$BASE.img"
if [ -n "$ZIP" ]; then cp "$ZIP" "$DIST/$BASE.zip"; else echo "::warning::no OrangeFox zip was built"; fi
T=$(mktemp -d); cp "$IMG" "$T/recovery.img"; tar -cf "$DIST/$BASE.tar" -C "$T" recovery.img; rm -rf "$T"
( cd "$DIST" && sha256sum * > SHA256SUMS.txt )
ls -l "$DIST"
