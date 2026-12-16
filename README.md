# OrangeFox R12.0 for Galaxy A50

OrangeFox R12.0 for the Samsung Galaxy A50 (SM-A505F, a50dd, Exynos 9610).
A GitHub Actions workflow builds it from the OrangeFox sources. It starts from the settings of OrangeFox R11.1_2 and adds the work done for TWRP.

## Two zips

| | `OrangeFox_A50_<version>.zip` | `OrangeFox_A50_<version>_erofs.zip` |
| --- | --- | --- |
| Kernel | Linux 4.14.194 Mint | Linux 4.14.357 |
| Samsung crypto (FMP) | yes | no |
| EROFS | no | yes |
| f2fs compression | no | yes |
| OverlayFS, FS-Verity, Incremental FS | no | yes |
| Inline crypto (`SCSI_UFS_CRYPTO`) | no | yes |
| NTFS | no | yes |
| `lpsel`: plain or super layout picked at boot | yes | yes |
| `xzcat`, `unxz`, `busybox` | yes | yes |
| `/system_root` mount point | yes | yes |

The kernel rows come from the kernel config stored inside each image.
`<version>` is read from the built recovery, for example `R12.0`.

## What is kept from R11.1_2

The kernel is not kept. R11.1_2 has 4.14.200. This build uses 4.14.194, the same as the TWRP zip.

- The boot cmdline: `androidboot.hardware=exynos9610 androidboot.selinux=permissive`.
- The build variables: advanced security, bash, nano, LZMA ramdisk, Magisk boot tools, OTA resource decrypt, no treble check, screen height 2340, status bar indent 48.
- The `/system_root` mount point.

## What is new

- OrangeFox R12.0 sources instead of the old 9.0 sources.
- Dynamic partitions with a boot-time layout choice (`twrp_applet lpsel`).
- The erofs zip with kernel 4.14.357.
- CI checks: the R12 version string, the kernel string, the 64 MB size limit, the rc lines, the fstab files.

## Status

Tested:
- The flasher applet self tests on x86 (19 pass).
- The CI build. Both zips build and pass the checks: version `R12.0`, the kernel string, `lpdump`, `lptools`, the rc lines, the fstab files, and the 64 MB limit.
- Branch `12.1` gives R12.0.

Not tested:
- Build variables that R12.0 may silently ignore. Obsolete ones fail the build, and the CI renames them.
- Booting either zip on a phone.
- Mounting a super layout on the `system` partition.

## Files

```
.github/workflows/build-orangefox.yml   the build
ci/dynamic-parts.sh                     dynamic partitions, lpsel, fstab and flags
ci/variant-erofs.sh                     kernel 4.14.357 and f2fs options
ci/fox-vars.sh                          OrangeFox build variables
ci/check-and-pack.sh                    checks, names, tar for Odin
flasher/twrp_flasher.c                  the applet (xzcat, unxz, busybox, lpsel)
patches/0001-twrp-a50.patch             device tree patch
prebuilt/erofs/                         kernel 4.14.357, dtbo, usb rc
tests/run_tests.sh                      self tests
```
