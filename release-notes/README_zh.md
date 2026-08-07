# RK-ZYNQ7100 + FMCOMMS2 固件

[English](README.md)

版本：`v0.2.0-rc1`

本版本用同一次 PetaLinux 构建生成两套部署包：

- `sd_boot`：SD 第一分区放置 `BOOT.BIN`、`boot.scr` 和 `image.ub`，第二分区
  写入 `rootfs.ext4`。
- `qspi_emmc`：QSPI 写入 `BOOT.BIN`、`boot.scr` 和 `image.ub`，eMMC 第一分区
  写入 `rootfs.ext4`。

启动脚本通过 U-Boot 的 `modeboot` 严格遵循 Zynq 启动拨码。部署前请使用附带的
`SHA256SUMS.txt` 校验全部文件。

启动后可以使用串口控制台，或者连接 USB Device 接口。RNDIS 板端地址为
`192.168.2.1/24`，网络 IIO 使用 TCP 30431 端口。

这是独立社区移植，不是 Analog Devices 官方固件。
