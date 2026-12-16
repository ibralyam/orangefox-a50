# Changelog

## Unreleased

- First version. OrangeFox R12.0 from the 12.1 sources.
- Kept the cmdline and build variables of R11.1_2. The kernel is 4.14.194 (device tree default), not 4.14.200.
- Fixed the CI: the OrangeFox setup script removed the arm64 compiler, so the applet step failed with exit code 127. The compiler is now installed after it.
- Added dynamic partitions with `lpsel`, and the erofs zip.
- Not built yet.
