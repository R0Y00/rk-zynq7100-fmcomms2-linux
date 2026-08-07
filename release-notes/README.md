# RK-ZYNQ7100 + FMCOMMS2 firmware

[中文说明](README_zh.md)

Release: `v0.2.0-rc1`

This release contains two deployment bundles built from the same PetaLinux
artifacts:

- `sd_boot`: `BOOT.BIN`, `boot.scr`, and `image.ub` on SD partition 1;
  `rootfs.ext4` on SD partition 2.
- `qspi_emmc`: `BOOT.BIN`, `boot.scr`, and `image.ub` in QSPI;
  `rootfs.ext4` on eMMC partition 1.

The boot script follows the Zynq boot-mode pins through U-Boot's `modeboot`
value. Verify all files with the supplied `SHA256SUMS.txt` before deployment.

After boot, use the UART console or connect the USB Device port. The board uses
`192.168.2.1/24` on the RNDIS interface and serves network IIO on TCP port
30431.

This is an independent community port, not an official Analog Devices firmware
release.
