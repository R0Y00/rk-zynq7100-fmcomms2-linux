# One build for SD and QSPI/eMMC boot

[中文说明](emmc-rootfs_zh.md)

The validated hardware exposes removable SD as `mmc0`, the 8 GB on-board eMMC
as `mmc1`, and 64 MiB of dual-parallel QSPI. The repository uses one EXT4-rootfs
PetaLinux configuration and one set of build artifacts for both deployment
methods.

```bash
bash petalinux/install_into_project.sh /path/to/project
cd /path/to/project
petalinux-build
bash /path/to/repo/petalinux/package_all_boot.sh "$PWD"
```

The universal `boot.scr` follows U-Boot's `modeboot` value at runtime:

1. `sdboot` loads `image.ub` from SD partition 1. Linux uses SD partition 2 as
   root when it is EXT4, otherwise it uses eMMC partition 1.
2. `qspiboot` reads `image.ub` from its fixed QSPI offset and always uses eMMC
   partition 1 as root. An inserted SD card does not override this path.

## SD deployment

Copy `BOOT.BIN`, `boot.scr`, and `image.ub` from `out/sd_boot` to SD partition
1 (FAT). Write `rootfs.ext4` to SD partition 2, or leave partition 2 absent to
use the already-installed eMMC root filesystem.

## QSPI + eMMC deployment

`out/qspi_emmc/FLASH_LAYOUT.txt` contains the checked QSPI offsets. The current
layout reserves 20 MiB for the bitstream-containing `BOOT.BIN`, 256 KiB for
`boot.scr`, and the remaining image slot for `image.ub`, while leaving the last
1 MiB reserved. Write `rootfs.ext4` to eMMC partition 1.

Writing `rootfs.ext4` destroys the existing contents of the target partition.
Back up the factory image and verify the selected MMC device before writing.
The repository scripts only package files; they never program a connected
board. For deployment through JTAG and U-Boot without an SD-card reader, see
[jtag-deployment.md](jtag-deployment.md). For Ethernet transfer through U-Boot,
see [tftp-deployment.md](tftp-deployment.md).
