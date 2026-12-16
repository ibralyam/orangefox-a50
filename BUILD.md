# Build

1. Fork the repo.
2. Open Actions. Pick "Build OrangeFox for Galaxy A50".
3. Run the workflow. The branch is `12.1` by default. `14.1` needs about 85 GB of disk and is not tested.
4. Download `orangefox-a50` and `orangefox-a50-erofs` when it ends.

Each artifact has a zip, an img, a tar for Odin (it holds `recovery.img`) and `SHA256SUMS.txt`.

## What the workflow does

1. Runs the 19 self tests.
2. Builds a static arm64 applet. The cross compiler is installed after the OrangeFox setup script, because that script removes it.
3. Syncs OrangeFox with `orangefox_sync.sh --branch <branch>`.
4. Clones the device tree. Applies the patch, `dynamic-parts.sh`, and `fox-vars.sh`.
5. Builds with `lunch twrp_a50-eng`, then `mka adbd recoveryimage`.
6. Checks and packs the first zip.
7. Runs `variant-erofs.sh`, rebuilds, checks and packs the erofs zip.

Step 7 may fail. The first zip is already uploaded by then.

## If a check fails

- `no R12.x string`: the branch is not R12.0. Read the "Show the OrangeFox version" step.
- `kernel ... not found`: the kernel file was not picked up. Check `prebuilt/`.
- `image is bigger`: the image is over 64 MB.
- `not in ramdisk: lpdump`: only a warning. OrangeFox may name or place it differently.
