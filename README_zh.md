# RK-ZYNQ7100 + FMCOMMS2 Linux/IIO 移植

本项目把 Analog Devices FMCOMMS2/AD9361 的 HDL 与 Linux IIO 软件栈移植到
RK-ZYNQ7100 XC7Z100 开发板，并提供兼容 Pluto 的以太网、RNDIS 和 USB
FunctionFS 主机接口。

[English](README.md)

## 已验证功能

- AD9361 SPI 识别、初始化和数字接口调谐
- ADI AXI AD9361 ADC/DDS 核
- RX/TX AXI DMAC，以及正确的 Zynq GIC 中断映射
- Linux IIO 和 TCP 30431 端口上的 `iiod`
- USB3320 ULPI USB 2.0 Device 模式
- RNDIS、ACM 串口、只读信息盘和 IIO FunctionFS 复合设备
- IIO Oscilloscope、libiio、SDR++ 和 GNU Radio 主机访问
- 裸机 AXI/SPI/DMA 自检和 ADI no-OS 初始化

## 硬件参数

- XC7Z100-2FFG900，1 GiB DDR
- AD-FMCOMMS2-EBZ，40 MHz 参考时钟
- PS SPI0 CS0，mode 1；AD9361 reset 为 Zynq GPIO 100
- AXI AD9361：`0x79020000`
- RX DMAC：`0x7c400000`，GIC 89
- TX DMAC：`0x7c420000`，GIC 88
- SD0：可移除 SD 卡
- SD1：板载 KLM8G1GETF-B041 8 GB eMMC，4-bit HS-MMC
- QSPI：两颗 W25Q256FVEI 双并联，总容量 64 MiB

## 一次构建，同时支持两种启动方式

准备 Vivado/PetaLinux 2025.2 和 Ubuntu 22.04，然后执行：

```bash
source "$HOME/petalinux/2025.2/settings.sh"
cd /path/to/petalinux/project
bash /path/to/repo/petalinux/install_into_project.sh "$PWD"
petalinux-build
bash /path/to/repo/petalinux/package_all_boot.sh "$PWD"
```

同一次构建会生成两套部署文件：

- `out/sd_boot`：SD 卡 FAT 分区放 `BOOT.BIN`、`boot.scr`、`image.ub`，第二个
  ext4 分区写入 `rootfs.ext4`。
- `out/qspi_emmc`：将 `BOOT.BIN`、`boot.scr`、`image.ub` 写入 QSPI，eMMC
  第一分区写入同一个 `rootfs.ext4`。

通用 `boot.scr` 根据 U-Boot 的 `modeboot` 判断启动介质：`sdboot` 从 SD 加载，
`qspiboot` 从 QSPI 加载并使用 eMMC 根文件系统。即使插着 SD 卡，它也不会覆盖拨码
选择的 QSPI 启动。无需切换构建配置，也无需为两种方案分别构建。布局和烧写安全说明见
[docs/emmc-rootfs_zh.md](docs/emmc-rootfs_zh.md)；没有读卡器时的 JTAG 部署流程见
[docs/jtag-deployment_zh.md](docs/jtag-deployment_zh.md)；开发板与服务器网络可达时也可使用
[TFTP 部署流程](docs/tftp-deployment_zh.md)。

## 发布和许可

本仓库以源码为主，不提交工具安装包、构建缓存、完整第三方仓库或预编译启动镜像。
经上板验证的固件应通过 GitHub Release 附件发布。当前版本说明见
[release-notes/v0.2.0-rc1_zh.md](release-notes/v0.2.0-rc1_zh.md)。

项目为独立社区移植，不受 Analog Devices 或 AMD 官方支持。重新发布前请阅读
[NOTICE_zh.md](NOTICE_zh.md) 和各组件许可证。
