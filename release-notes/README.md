# RK-ZYNQ7100 + FMCOMMS2 firmware

[中文说明](README_zh.md)

Release: `v0.1.0-rc1`

Required files on the FAT32 SD boot partition:

- `BOOT.BIN`
- `boot.scr`
- `image.ub`

`system.dtb` is supplied for inspection. Verify all files with
`SHA256SUMS.txt`.

After boot, use the UART console or connect the USB Device port. The board uses
`192.168.2.1/24` on the RNDIS interface and serves network IIO on TCP port
30431.

This is an independent community port, not an official Analog Devices firmware
release.
