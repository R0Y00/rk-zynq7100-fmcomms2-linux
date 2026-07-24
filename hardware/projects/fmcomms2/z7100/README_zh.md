# RK-ZYNQ7100 开发板上的 FMCOMMS2

[English](README.md)

本目标使用本地 `ps_reference.tcl` 作为 PS7 DDR/MIO 配置来源，AD9361
数据通路来自
[`UPSTREAM_VERSIONS_zh.md`](../../../../UPSTREAM_VERSIONS_zh.md)
记录的固定 ADI HDL commit。

经过验证的开发板约束文件和最终导出的 PS 配置都已经包含在仓库中，详见
[`hardware/README_zh.md`](../../../README_zh.md)。

在 Vivado 2025.2 Tcl Shell 中构建库：

```tcl
cd /path/to/hdl/projects/fmcomms2/z7100
set ::env(ADI_IGNORE_VERSION_CHECK) 1
source ../../scripts/adi_make.tcl
adi_make::lib all
```

库打包完成后，重新打开 Vivado Tcl Shell：

```tcl
cd /path/to/hdl/projects/fmcomms2/z7100
set ::env(ADI_IGNORE_VERSION_CHECK) 1
source system_project.tcl
```

工程脚本明确选择 `xc7z100ffg900-2` 和 Vivado 2025.2。
