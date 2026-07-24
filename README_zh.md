# RK-ZYNQ7100 + FMCOMMS2 Linux/IIO 移植

本项目把 Analog Devices FMCOMMS2/AD9361 的 HDL 与 Linux IIO 软件栈移植到
RK-ZYNQ7100 XC7Z100 开发板，并提供 Pluto 兼容的网络、RNDIS 和 USB
FunctionFS 主机接口。

## 已完成验证

- AD9361 SPI 识别、初始化及数字接口调谐
- ADI AXI AD9361 ADC/DDS 核
- RX/TX AXI DMAC 与正确的 Zynq GIC 中断映射
- 本地 IIO 与 TCP 30431 端口上的 `iiod`
- USB3320 ULPI USB 2.0 Device 模式
- RNDIS、ACM 串口、只读信息盘和 IIO FunctionFS 复合设备
- IIO Oscilloscope、libiio、SDR++ 与 GNU Radio 主机访问
- 裸机 AXI/SPI/DMA 自检及 ADI no-OS 初始化

## 已验证硬件参数

- XC7Z100-2FFG900
- 1 GiB DDR
- AD-FMCOMMS2-EBZ
- AD9361 40 MHz 参考时钟
- PS SPI0、CS0、mode 1
- AD9361 reset：Zynq GPIO 100
- AXI AD9361：`0x79020000`
- RX DMAC：`0x7c400000`，GIC 89
- TX DMAC：`0x7c420000`，GIC 88

仓库已经包含经过验证的 RK-ZYNQ7100/FMCOMMS2 XDC 和最终 PS 配置，详见
[`hardware/README_zh.md`](hardware/README_zh.md)。

## 快速构建

准备 Vivado/Vitis/PetaLinux 2025.2 和 Ubuntu 22.04，然后：

```bash
source "$HOME/amd/petalinux/2025.2/settings.sh"
cd /path/to/petalinux/project
bash /path/to/repo/petalinux/install_into_project.sh "$PWD"
petalinux-build
bash /path/to/repo/petalinux/package_sd_boot.sh "$PWD"
```

生成的 SD 启动文件位于仓库的 `out/sd_boot`。完整步骤见
[`docs/petalinux-build_zh.md`](docs/petalinux-build_zh.md)。

## 预编译固件

经过上板验证的固件通过 GitHub Release 附件发布，不提交进 Git 历史。详见
[`release-notes/v0.1.0-rc1_zh.md`](release-notes/v0.1.0-rc1_zh.md)。

## 发布范围

仓库只发布移植源码、脚本和文档，不包含工具安装包、构建缓存、完整第三方仓库或
预编译启动镜像。后续如发布二进制 Release，应同时发布软件包
manifest、校验值和对应源码获取说明。

本项目是独立社区移植，不是 Analog Devices 官方 PlutoSDR 固件。

许可证与第三方归属说明见 [`NOTICE_zh.md`](NOTICE_zh.md)。
