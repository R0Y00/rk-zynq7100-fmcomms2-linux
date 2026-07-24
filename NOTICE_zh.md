# 许可证与归属说明

[English](NOTICE.md)

除非具体文件另有说明，本仓库原创的集成脚本、文档和板级适配代码使用 MIT
许可证。

- `hardware/` 是 Analog Devices HDL 的板级 overlay，需要配合 ADI HDL
  源码使用，并继续遵守 `LICENSES/adi-hdl-NOTICE.txt` 中说明的对应上游
  模块及构建系统许可证。
- `baremetal/ad9361_noos/main.c` 来源于 Analog Devices no-OS，源文件中保留
  了 ADI BSD 风格许可证声明。
- `petalinux/` 用于集成外部 `meta-adi` layer。本仓库不复制该 layer，其
  MIT 许可证原文保存在 `LICENSES/meta-adi-MIT.txt`。
- AMD Vivado、Vitis 和 PetaLinux 是外部工具链，本仓库不对其进行再分发。
- 经过验证的开发板 XDC 已获得权利方许可并包含在仓库中，最终导出的 PS 配置
  也作为工程源码发布。

`PlutoSDR`、`FMCOMMS2`、`AD9361` 等名称仅用于说明兼容硬件或协议。本项目
是独立社区移植，不是 Analog Devices 官方产品或官方固件。

许可证的英文原文是法律依据，本中文文档只用于帮助理解。
