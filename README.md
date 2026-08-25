# RK-ZYNQ7100 + FMCOMMS2 Linux/IIO port

[![Powered by OrcaRouter](https://img.shields.io/badge/Powered_by-OrcaRouter-2563eb)](https://www.orcarouter.ai/ref/ref_c0a5a8068ec21e2ba606)

Community port of the Analog Devices FMCOMMS2/AD9361 HDL and Linux IIO stack to
the RK-ZYNQ7100 XC7Z100 development board. The project provides a
Pluto-compatible host interface over Ethernet/RNDIS and USB FunctionFS while
preserving the custom hardware identity.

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

- XC7Z100-2FFG900 and 1 GiB DDR
- AD-FMCOMMS2-EBZ with a 40 MHz AD9361 reference clock
- PS SPI0 CS0, mode 1; AD9361 reset on Zynq GPIO 100
- AXI AD9361 at `0x79020000`
- RX DMAC at `0x7c400000`, GIC 89
- TX DMAC at `0x7c420000`, GIC 88
- Removable SD on SD0
- KLM8G1GETF-B041 8 GB eMMC on SD1, 4-bit HS-MMC
- Two dual-parallel W25Q256FVEI devices, 64 MiB total QSPI

The validated RK-ZYNQ7100/FMCOMMS2 XDC and final PS configuration are included.
See [`hardware/README.md`](hardware/README.md) or
[`hardware/README_zh.md`](hardware/README_zh.md).

## One build, two boot methods

Build/export a Vivado 2025.2 XSA, install PetaLinux 2025.2 on Ubuntu 22.04,
create/import the PetaLinux project, then run:

```bash
source "$HOME/petalinux/2025.2/settings.sh"
cd /path/to/petalinux/project
bash /path/to/this/repo/petalinux/install_into_project.sh "$PWD"
petalinux-build
bash /path/to/this/repo/petalinux/package_all_boot.sh "$PWD"
```

The single build produces both `out/sd_boot` and `out/qspi_emmc`. The universal
boot script follows U-Boot's `modeboot` value: `sdboot` loads the SD image and
`qspiboot` loads the QSPI image with an eMMC root filesystem. An inserted SD
card never overrides a QSPI-selected boot. SD partition 2 and eMMC partition 1
use the same `rootfs.ext4` artifact. No profile switch or second build is
required.

Detailed steps are in [`docs/petalinux-build.md`](docs/petalinux-build.md), the
storage layouts are in [`docs/emmc-rootfs.md`](docs/emmc-rootfs.md), and
deployment without an SD-card reader is covered by
[`docs/jtag-deployment.md`](docs/jtag-deployment.md). Boards with reachable
Ethernet can instead use the guarded
[`docs/tftp-deployment.md`](docs/tftp-deployment.md) workflow.

## Binary releases

Prebuilt, board-tested firmware is distributed as GitHub Release assets rather
than committed to Git. See
[`release-notes/v0.2.0-rc1.md`](release-notes/v0.2.0-rc1.md).

## Scope and license

This source-first repository intentionally excludes tool installers,
Vivado/PetaLinux caches, complete upstream repositories and prebuilt boot
images. It is independent and is not supported or endorsed by Analog Devices
or AMD.

Original integration material is MIT licensed. Derived and third-party
material retains its applicable upstream license. Read [`NOTICE.md`](NOTICE.md)
before redistributing a bitstream or binary image.
