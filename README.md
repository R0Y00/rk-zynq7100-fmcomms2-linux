# RK-ZYNQ7100 + FMCOMMS2 Linux/IIO port

Community port of the Analog Devices FMCOMMS2/AD9361 HDL and Linux IIO stack to
the RK-ZYNQ7100 XC7Z100 development board. The project provides a
Pluto-compatible host
interface over Ethernet/RNDIS and USB FunctionFS while preserving the custom
hardware identity.

[中文说明](README_zh.md)

## Validated features

- AD9361 SPI probe and digital interface tuning
- ADI AXI AD9361 ADC/DDS cores
- RX and TX AXI DMAC, including corrected Zynq GIC interrupt mapping
- Native Linux IIO and `iiod` on TCP port 30431
- USB 2.0 ULPI peripheral through an SMSC USB3320
- Composite USB RNDIS, ACM serial, read-only information disk and IIO FunctionFS
- IIO Oscilloscope, libiio capture, SDR++ and GNU Radio host access
- Bare-metal AXI/SPI/DMA self-test and ADI no-OS initialization

## Hardware assumptions

- XC7Z100-2FFG900
- 1 GiB DDR
- AD-FMCOMMS2-EBZ
- AD9361 reference clock: 40 MHz
- PS SPI0 CS0, mode 1
- AD9361 reset: Zynq GPIO 100
- AXI AD9361: `0x79020000`
- RX DMAC: `0x7c400000`, GIC 89
- TX DMAC: `0x7c420000`, GIC 88

The validated RK-ZYNQ7100/FMCOMMS2 XDC and final PS configuration are included.
See
[`hardware/README.md`](hardware/README.md) or
[`hardware/README_zh.md`](hardware/README_zh.md).

## Quick start

1. Build/export a Vivado 2025.2 XSA with the validated ADI HDL design.
2. Install PetaLinux 2025.2 on Ubuntu 22.04.
3. Create a Zynq PetaLinux project and import the XSA.
4. Run:

```bash
source "$HOME/amd/petalinux/2025.2/settings.sh"
cd /path/to/petalinux/project
bash /path/to/this/repo/petalinux/install_into_project.sh "$PWD"
petalinux-build
bash /path/to/this/repo/petalinux/package_sd_boot.sh "$PWD"
```

Copy `out/sd_boot/BOOT.BIN`, `boot.scr` and `image.ub` to the FAT boot
partition. Detailed steps and validation commands are in
[`docs/petalinux-build.md`](docs/petalinux-build.md) and
[`docs/verification.md`](docs/verification.md). Chinese versions are linked
from each document.

## Binary releases

Prebuilt, board-tested firmware is distributed as GitHub Release assets rather
than committed to Git. See [`release-notes/v0.1.0-rc1.md`](release-notes/v0.1.0-rc1.md).

## Scope

This repository is source-first. It intentionally excludes tool installers,
Vivado/PetaLinux caches, complete upstream repositories and prebuilt boot
images.

This project is independent and is not supported or endorsed by Analog
Devices or AMD.

## License

Original integration material is MIT licensed. Derived and third-party material
retains its applicable upstream license. Read [`NOTICE.md`](NOTICE.md) before
redistributing a bitstream or binary image.
