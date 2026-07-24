# RK-ZYNQ7100 + FMCOMMS2 固件

[English](README.md)

版本：`v0.1.0-rc1`

FAT32 SD 启动分区必须包含：

- `BOOT.BIN`
- `boot.scr`
- `image.ub`

`system.dtb` 用于检查。请使用 `SHA256SUMS.txt` 校验所有文件。

启动后可以使用串口控制台，或者连接 USB Device 接口。RNDIS 板端地址为
`192.168.2.1/24`，网络 IIO 使用 TCP 30431 端口。

这是独立社区移植，不是 Analog Devices 官方固件。
