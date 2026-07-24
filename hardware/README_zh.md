# 硬件 overlay

[English](README.md)

`projects/` 中的文件需要复制到指定版本的 ADI HDL 仓库。经过验证的载板文件
已经放在 `board-files/`：

- `system_constr.xdc`：RK-ZYNQ7100/FMCOMMS2 管脚约束。
- `ps_reference.tcl`：最终 PS7 DDR、MIO、时钟和外设配置，包含 MIO28–39
  上的 USB0 ULPI，以及 MIO7 上的低有效 USB reset。

安装完整 overlay：

```bash
bash hardware/install_overlay.sh /path/to/hdl
```

脚本默认不会覆盖已经存在的目标。如确认需要覆盖，可设置：

```bash
export Z7100_OVERWRITE_HDL_OVERLAY=1
```

已验证的 HDL commit 和工具版本见
[`UPSTREAM_VERSIONS_zh.md`](../UPSTREAM_VERSIONS_zh.md)。工程器件为
`xc7z100ffg900-2`。

把本工程用于其他载板时，不要直接照搬地址映射、reset GPIO 或中断编号。
