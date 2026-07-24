# FMCOMMS2 on the RK-ZYNQ7100 development board

[中文说明](README_zh.md)

This target uses a local `ps_reference.tcl` export as the authoritative PS7
DDR/MIO configuration. The AD9361 data path comes from the pinned ADI HDL
revision documented in
[`UPSTREAM_VERSIONS.md`](../../../../UPSTREAM_VERSIONS.md).

The validated carrier constraint and final exported PS configuration are
included in this repository; see
[`hardware/README.md`](../../../README.md).

Build from a Vivado 2025.2 Tcl shell:

```tcl
cd /path/to/hdl/projects/fmcomms2/z7100
set ::env(ADI_IGNORE_VERSION_CHECK) 1
source ../../scripts/adi_make.tcl
adi_make::lib all
```

After the libraries have been packaged, start a new Vivado Tcl shell and run:

```tcl
cd /path/to/hdl/projects/fmcomms2/z7100
set ::env(ADI_IGNORE_VERSION_CHECK) 1
source system_project.tcl
```

The project script explicitly selects `xc7z100ffg900-2` and Vivado 2025.2.
