# Bare-metal validation

[中文说明](README_zh.md)

`self_test/ad9361_test.c` performs the initial AXI core, DMAC, GPIO and AD9361
SPI product-ID checks.

`ad9361_noos/main.c` is the validated ADI no-OS application entry point. It
initializes AD9361, enables the ADI HDL DDS/DMA path and prints RX channel
statistics. The source retains the upstream ADI license notice.

These are application sources, not complete generated Vitis workspaces. Create
a Vitis 2025.2 standalone application from the exported XSA and add the source
plus the corresponding pinned no-OS dependencies. Generated platform files and
absolute paths are intentionally excluded.
