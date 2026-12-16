#!/bin/bash
set -euo pipefail

D="${1:?usage: fox-vars.sh <device tree dir> [fox source dir]}"
FOX="${2:-}"
OUT="$D/vendorsetup.sh"

{
  [ -f "$OUT" ] && cat "$OUT"
  cat <<'EOT'

export FOX_BUILD_DEVICE=a50
export FOX_BUILD_TYPE=Stable
export OF_MAINTAINER="Unofficial @ibralyam"
export FOX_VARIANT=default
export FOX_ADVANCED_SECURITY=1
export FOX_REPLACE_BUSYBOX_PS=1
export FOX_USE_BASH_SHELL=1
export OF_USE_LZMA_COMPRESSION=1
export FOX_USE_NANO_EDITOR=1
export FOX_USE_TWRP_RECOVERY_IMAGE_BUILDER=1
export FOX_RECOVERY_INSTALL_PARTITION=/dev/block/platform/13520000.ufs/by-name/recovery
export OF_DISABLE_MIUI_SPECIFIC_FEATURES=1
export OF_DONT_PATCH_ENCRYPTED_DEVICE=1
export OF_FLASHLIGHT_ENABLE=0
export OF_NO_TREBLE_COMPATIBILITY_CHECK=1
export OF_OTA_RES_DECRYPT=1
export OF_SCREEN_H=2340
export OF_STATUS_INDENT_LEFT=48
export OF_STATUS_INDENT_RIGHT=48
export OF_USE_MAGISKBOOT=1
export OF_USE_MAGISKBOOT_FOR_ALL_PATCHES=1
export OF_USE_NEW_MAGISKBOOT=1
EOT
} > "$OUT.new"
mv "$OUT.new" "$OUT"
if [ -n "$FOX" ] && [ -d "$FOX/bootable/recovery" ]; then
  echo "--- obsolete variable lines in the OrangeFox sources"
  grep -rhn 'is obsolete' "$FOX/bootable/recovery" --include='*.mk' | cut -c1-240 | head -60 || true
  grep -rhoE '"[A-Z_0-9]+" is obsolete\. Use "export [A-Z_0-9]+=' "$FOX/bootable/recovery" --include='*.mk' | sort -u | while IFS= read -r L; do
    OLD=$(printf '%s' "$L" | sed -E 's/^"([A-Z_0-9]+)".*/\1/')
    NEW=$(printf '%s' "$L" | sed -E 's/.*export ([A-Z_0-9]+)=$/\1/')
    if grep -q "^export $OLD=" "$OUT"; then
      sed -i "s/^export $OLD=/export $NEW=/" "$OUT"
      echo "renamed $OLD -> $NEW"
    fi
  done
fi
grep -q 'OF_SCREEN_H=2340' "$OUT"
echo "fox vars written to $OUT"
