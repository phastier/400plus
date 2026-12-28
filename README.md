# 400plus
A firmware hack for the Canon 400D / XTi digital camera

## Modernizing 400plus

I’m [Philippe (@phastier)](https://github.com/phastier). I started this fork
to keep 400plus buildable on current hardware, starting with my Apple Silicon
Mac and my Canon EOS 400D. It builds on the work of the
[original 400plus contributors](https://github.com/400plus/400plus)
at tag `20160404-10`.

I’m working with **ChatGPT (OpenAI Codex)** to audit the code, implement
changes, run build tests and document the results. I review the changes
and decide what to publish.

**Experimental.** The first milestone is a reproducible build on Apple
Silicon. The resulting image passes static checks, but has yet to be tested
on the camera. Please do not install it on your 400D.

See the [fork changelog](CHANGELOG.md) for what changed, how we tested it
and what remains open, or jump to [build instructions](#building-on-apple-silicon).

### Future work

A native macOS companion app is planned for preparing CompactFlash cards.
The proposed first version would identify the card and camera model,
back up the existing files, copy a compatible build and verify it by
reading the files back before ejecting the card. This is a roadmap item.

## About

`400plus` is a free firmware enhancement software which offers additional functionality and capabilities for your Canon 400D/XTi camera, in both a non-destructive and non-permanent way. It works by loading into your camera's memory automatically upon boot-up to enhance the native camera firmware; but it is not a permanent firmware upgrade, and can easily be removed.

_This software is similar to what [Magic Lantern](http://magiclantern.wikia.com/wiki/Magic_Lantern_Firmware_Wiki) is for the DryOS cameras, though it is designed specifically for the Canon 400D/XTi and will not work with other camera models. For info about porting `400plus` to your camera, please visit [the Magic Lantern wiki](http://magiclantern.wikia.com/wiki/Other_dslr)._

## Features

Some of the most popular features of `400plus` are:
  * Custom modes:
    * Complete snapshots of all settings and parameters.
    * Can be assigned to any scene mode for a quick access.
    * Store up to 16 custom modes on each CF card.
  * Scripting support:
    * Extended AEB,
    * Flash, Aperture, Exposure, and ISO based AEB,
    * Ultra-long exposures, featuring a long-exposure calculator,
    * Intervalometer, featuring a time-lapse calculator,
    * Bulb-ramping,
    * Self-timer,
    * Touch-less trigger,
    * Depth of field and hyperfocal calculator.
  * Extended range for some parameters, line Av or Flash compensation.
  * Custom white balance, up to 16 color temperatures can be named and stored.
  * View and change the ISO while looking through the viewfinder.
  * Our own configurable AutoISO.
  * Safety Shift for creative modes.
  * Extended AF patterns.
  * Intermediate ISO values.
  * Spot metering mode.
  * Multi-spot metering.
  * Fixed exposure for M mode.
  * Quick exposure button for M mode.
  * Configurable buttons.
  * RAW file format output for auto modes. 
  * Release counter.

`400plus` has been translated into several languages, and can even be translated to languages not supported by the camera.

## Instructions

_Please, read "[a word of warning](https://github.com/400plus/400plus/wiki/A-word-of-warning)" at [our wiki](https://github.com/400plus/400plus/wiki) before doing anything else._

There is a [user guide](https://github.com/400plus/400plus/wiki/User-guide), where you can get a better idea of what to expect from this project. Then, if you want to give it a try, there is also an [installation guide](https://github.com/400plus/400plus/wiki/Firmware-Hack-Installation).

## Downloads

Visit our [releases page](https://github.com/400plus/400plus/releases) to obtain `400plus`.

## Support

We have the following support channels:
  * The [issues page](https://github.com/400plus/400plus/issues) in this site.
  * The [official board](http://chdk.setepontos.com/index.php?board=33.0) at the [CHDK forums](http://chdk.setepontos.com/) (see the [main thread](http://chdk.setepontos.com/index.php?topic=3290.0) first).
  * We even have a [mailing list](http://groups.google.com/group/400plus) available.

## Building on Apple Silicon

This branch targets the EOS 400D / XTi (ARM946E-S, ARMv5TE, ARM state,
little-endian, software floating point). The build was tested with native
macOS GNU Make 3.81 and Homebrew GNU Make 4.4.1, Arm GCC 16.2 and Binutils
2.47. Perl is required. The only linked compiler library is libgcc.

```sh
brew install arm-none-eabi-gcc
make -j4
make check
```

The default target builds and checks `AUTOEXEC.BIN` and generates
`languages.ini`. It never installs anything. Inspect `AUTOEXEC.arm.elf`
and `autoexec.map` for symbols and memory usage. Use `make clean` before
switching toolchain versions. Override `CROSS_COMPILE` for a different
GNU Arm toolchain. Use `make template` only to regenerate the tracked
translation template.

`make RELEASE=20160404-10` selects release code and embeds the given label.
Use a distinct label for local experiments. The separate `make release
RELEASE=...` packaging target archives the Git index, including staged
changes but excluding unstaged edits. It requires Git and zip.

The loader copies 128 KiB to 0x7E0000. There is no C runtime startup,
so the flat image includes explicit zeros for static storage. The linker
enforces the memory limit. The checker verifies the architecture, entry
point, branch to main, symbol resolution, layout, zeroed storage and
agreement between ELF and BIN.

Run `make check-abi` to check the target C types, structure layouts and
selected function declarations without linking an image. `make check`
also checks 14 absolute Canon and VxWorks symbol addresses in the ELF.
These checks use the source declarations, the GCC 16 build and selected
observations from the original 20160404-10 binary. See the [saved file layout notes](CHANGELOG.md#saved-file-layouts)
before reusing settings from older builds.

**Experimental build.** These checks cannot establish compatibility with
Canon firmware, VxWorks or previously saved settings. Do not install this
build on a camera until those checks and a hardware test plan are complete.
