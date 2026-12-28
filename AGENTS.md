# Working on 400plus

## Scope and workflow

- Read README.md and the Unreleased section of CHANGELOG.md first. Check
  `git status -sb` and the recent commits before editing. Preserve local changes.
- This fork modernizes 400plus for the Canon EOS 400D / Digital Rebel XTi
  running Canon 1.1.1. The upstream baseline is tag `20160404-10`. Keep
  toolchain work separate from changes to photographic behavior.
- Discuss the work in French. Write repository documentation, code comments
  and suggested commit messages in English. Record significant changes,
  tests and remaining uncertainties in CHANGELOG.md. Update README.md when
  build instructions, user-facing behavior or project status change.
- The maintainer handles staging, commits and pushes. Provide exact commands
  with a brief explanation and list the intended files explicitly. Do not
  publish, switch branches or change Git configuration on your own.

## Build and verification

- On Apple Silicon use GNU Make, Perl and Homebrew `arm-none-eabi-gcc`
  with Binutils. The tested toolchain is GCC 16.2 and Binutils 2.47.
  Link against libgcc only. Preserve GNU Make 3.81 and 4.4.1 compatibility.
- Run `make -j8` and `make check` after code changes. Use `make check-abi`
  for standalone layout checks. For toolchain changes test clean and
  incremental builds and switching between development and release flags.
  Use a distinct test label such as `make -j8 RELEASE=local-test`.
  The separate `make release` packaging target exports the Git index.
- Target ARM946E-S, ARMv5TE, ARM state, little-endian, software floating point.
  The loader copies 128 KiB from 0x800000 to 0x7E0000. Keep the entry branch
  first, preserve the TRASH startup path and include zeroed static storage
  in the image. Review link.script, main.c and tools/check-image.sh together.
- Preserve the Canon and VxWorks interfaces and the existing CF record formats.
  Check tools/check-abi.c before changing types. PERSIST v1 is 24 bytes
  including its version word. The 32-bit script ID starts at payload offset 4.
  A successful build alone cannot establish hardware compatibility.

## Boundaries

- Keep local reference images, card backups and generated binaries out of Git.
  Treat reference files as read-only. Distinguish upstream binaries from local builds.
- For routine development, avoid `make install`, writes to removable media
  and camera preparation. These are separate hardware operations requiring
  explicit approval. Never assume a previously observed disk number is current.
