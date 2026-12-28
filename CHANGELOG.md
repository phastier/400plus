# 400plus fork changelog

This log tracks changes in [phastier/400plus](https://github.com/phastier/400plus)
since the upstream [20160404-10](https://github.com/400plus/400plus/tree/20160404-10)
tag. The original camera features are listed in the [README](README.md#features).

## Unreleased

### 2026-12-28 — Restore the original PERSIST v1 layout

The [20160404-10 release](https://github.com/400plus/400plus/releases/tag/20160404-10)
uses a 24-byte PERSIST record. The initial port expected 20 bytes and could
silently misread old settings because the version number was unchanged.
The script ID now uses an explicit 32-bit field, independent of enum width.
The ABI checks pin all five offsets and the payload size.

#### Evidence and verification

- Reference AUTOEXEC.BIN (91,888 bytes), SHA-256
  `8b7fdaf6026a93419f2e56847d3c69beacd944f6a5e1f8bab2e9d395f4702963`.
- Disassembled as little-endian ARM at 0x7E0000. The reference reads a
  four-byte version at 0x7EA4E8 and a 20-byte payload at 0x7EA50C.
  Writes at 0x7EA5B4 and 0x7EA5C4 use the same lengths. The instruction
  at 0x7F0774 stores a word at offset 4 for the script ID.
- The corrected GCC 16.2 release build (89,028 bytes with the same label)
  reads and writes 20 payload bytes. A synthetic ARM record with script
  ID 9 was byte-identical under `-fshort-enums` and `-fno-short-enums`.
  Only the timestamp comment differs in the generated language file.
- The entry branch in each image leads to a startup sequence that checks
  the TRASH button before relocation. Both copy 128 KiB from 0x800000
  to 0x7E0000. The new linker uses a local jump stub for CreateTask
  where the original branches directly to 0xFFB106CC.

The write lengths below match the reference. Actual CF records, complete
calling convention compatibility and camera behavior remain unverified.

### 2026-12-28 — ABI and memory layout checks

#### Changes

- Added [compile-time ABI checks](tools/check-abi.c) to `make check`.
  `make check-abi` runs them separately without adding code to the image.
  They cover ARM target options, C type widths, camera structures,
  selected task, queue and file declarations, and saved records.
- Added checks for 14 absolute RAM and ROM symbol addresses in the ELF
  against the assembly stubs from `20160404-10`.

#### Saved file layouts

Expected bytes written by the current build, including the four-byte
version word. These are record lengths, not measurements from a camera.

| File | Version | Payload | Total bytes |
| --- | --- | --- | ---: |
| SETTINGS | 0x4A | Settings, menu order, named temperatures | 1,640 |
| CMODES | 0x06 | Custom mode configuration | 632 |
| CMODES_* and AMODES_* | 0x4A | Camera state, settings, menu order | 952 |
| PERSIST | 0x01 | Last script, page and exposure state | 24 |

#### Verification

GCC 16.2 passed the same layout checks against both the unmodified
`20160404-10` headers and the fork. Development and release builds passed
the image checks. A test moving `DPData` by four bytes failed as expected.
Before the PERSIST fix, with `-fno-short-enums`, `script_t` grew from one byte to four and
`persist_t.last_script` moved from offset 1 to 4. The first ABI check incorrectly rejected
the historical layout. The release comparison above corrected that assumption.

#### Still to verify

Both header checks used the same compiler. Matching record lengths alone
cannot establish compatibility with all previously saved settings.
The address checks cannot verify ROM contents or calling conventions
on the camera.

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
