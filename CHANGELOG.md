# 400plus fork changelog

This log tracks changes in [phastier/400plus](https://github.com/phastier/400plus)
since the upstream [20160404-10](https://github.com/400plus/400plus/tree/20160404-10)
tag. The original camera features are listed in the [README](README.md#features).

## Unreleased

### 2026-12-28 — Native Apple Silicon build

[Commit 1a30817](https://github.com/phastier/400plus/commit/1a30817664e019aaeefdea89356a1bbc7b8f9364)
modernizes the build for the EOS 400D / Digital Rebel XTi. This milestone
adds no new photographic features.

#### Changes

- Switched from `arm-elf-gcc` to `arm-none-eabi-gcc` and linked against
  `libgcc` alone. Resolved conflicting cache declarations, redundant array
  checks and symbol names that collided with the GNU toolchain.
- Made `make` build and check the image without installing it. Isolated
  intermediate files in `build/` and removed the timestamp from `languages.ini`.
- Enforced the 128 KiB memory limit at link time and included zero-initialized
  storage in the image because the loader provides no C runtime startup.
- Added [image checks](tools/check-image.sh) for the ARM target, entry point,
  first branch, unresolved symbols, memory layout and agreement between the
  ELF executable and the raw binary.

#### Verification

On Apple Silicon, GCC 16.2 and Binutils 2.47 compiled all 99 source files.
Clean builds with GNU Make 3.81 and 4.4.1 produced byte-identical copies
of both `AUTOEXEC.BIN` and `languages.ini` for the same revision and flags.
The development image measured 89,012 bytes, leaving 42,060 bytes in the
reserved region. Development builds embed the Git revision.

Tests rejected a corrupted entry branch, a changed code byte, nonzero
data in the zero-initialized region and a simulated memory overflow.

#### Still to verify

Compare the generated code and data layouts with the historical build,
check Canon and VxWorks calling conventions and saved settings compatibility,
then plan a controlled test on the EOS 400D. No camera test has been performed.
