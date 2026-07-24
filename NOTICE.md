# Licensing and attribution

[中文说明](NOTICE_zh.md)

Original integration scripts, documentation and board-specific glue in this
repository are licensed under the MIT License unless a file states otherwise.

- `hardware/` is an overlay for Analog Devices HDL. It is intended to be used
  with an ADI HDL checkout and remains subject to the applicable upstream
  module/build-system terms described in `LICENSES/adi-hdl-NOTICE.txt`.
- `baremetal/ad9361_noos/main.c` is derived from Analog Devices no-OS and
  retains its ADI BSD-style notice in the source file.
- `petalinux/` integrates the external `meta-adi` layer. The layer itself is
  not vendored; its MIT license is reproduced in `LICENSES/meta-adi-MIT.txt`.
- AMD Vivado, Vitis and PetaLinux are external toolchains and are not
  redistributed by this repository.
- The validated carrier XDC is redistributed with permission from its rights
  holder. The final exported PS configuration is included as project source.

`PlutoSDR`, `FMCOMMS2`, `AD9361` and related names identify compatible
hardware or protocols. This is an independent community port and is not an
official Analog Devices product or firmware release.
