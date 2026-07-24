# 裸机验证

[English](README.md)

`self_test/ad9361_test.c` 用于最初的 AXI 核、DMAC、GPIO 和 AD9361 SPI
产品 ID 自检。

`ad9361_noos/main.c` 是已经验证的 ADI no-OS 应用入口。它会初始化
AD9361，启用 ADI HDL DDS/DMA 数据通路，并输出 RX 各通道统计数据。该文件
保留了上游 ADI 许可证声明。

这里发布的是应用源码，不是完整的 Vitis 生成工作区。使用时应通过导出的 XSA
在 Vitis 2025.2 中创建 standalone 应用，并加入对应固定版本的 no-OS 依赖。
生成的平台文件、编译缓存和绝对路径不会进入开源仓库。
