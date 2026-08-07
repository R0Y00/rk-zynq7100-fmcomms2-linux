# 一次构建，同时支持 SD 与 QSPI/eMMC 启动

[English](emmc-rootfs.md)

板上可移除 SD 对应 `mmc0`，8 GB eMMC 对应 `mmc1`，QSPI 为两颗
W25Q256FVEI 双并联组成的 64 MiB 存储器。本仓库只使用一套 EXT4 根文件系统配置，
两种启动方式共用同一次 PetaLinux 构建的产物。

```bash
bash petalinux/install_into_project.sh /path/to/project
cd /path/to/project
petalinux-build
bash /path/to/repo/petalinux/package_all_boot.sh "$PWD"
```

通用 `boot.scr` 在运行时根据 U-Boot 的 `modeboot` 选择介质：

1. `sdboot` 从 SD 第一分区加载 `image.ub`；若 SD 第二分区是 ext4，Linux 使用
   `/dev/mmcblk0p2`，否则使用 eMMC 的 `/dev/mmcblk1p1`。
2. `qspiboot` 从 QSPI 固定偏移读取 `image.ub`，并使用 `/dev/mmcblk1p1` 作为根
   文件系统。即使插着 SD 卡，也不会覆盖拨码选择的 QSPI 启动路径。

## SD 部署

把 `out/sd_boot` 中的 `BOOT.BIN`、`boot.scr`、`image.ub` 放入 SD 第一分区
（FAT），把 `rootfs.ext4` 写入 SD 第二分区。也可以不建立第二分区，此时 SD
只提供启动文件，根文件系统仍使用 eMMC。

## QSPI + eMMC 部署

QSPI 的准确偏移见 `out/qspi_emmc/FLASH_LAYOUT.txt`。当前布局为包含 FPGA
bitstream 的 `BOOT.BIN` 预留 20 MiB，为 `boot.scr` 预留 256 KiB，其后存放
`image.ub`，末尾 1 MiB 保留。eMMC 第一分区写入同一个 `rootfs.ext4`。

写入 `rootfs.ext4` 会覆盖目标分区原有内容。操作前必须备份出厂镜像并核对 MMC
设备。仓库脚本只生成部署文件，不会自动烧写开发板。
没有读卡器时，可按照 [JTAG 部署说明](jtag-deployment_zh.md)通过 JTAG 将文件送入
DDR，再由 U-Boot 完成 eMMC/QSPI 写入和读回校验；网络可达时也可按照
[TFTP 部署说明](tftp-deployment_zh.md)完成同样的写入和读回校验。
