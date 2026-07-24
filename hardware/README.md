# Hardware overlay

[中文说明](README_zh.md)

The files under `projects/` are copied into a checkout of the tested ADI HDL
revision. The validated carrier files are included under `board-files/`:

- `system_constr.xdc`: RK-ZYNQ7100/FMCOMMS2 pin constraints.
- `ps_reference.tcl`: final PS7 DDR, MIO, clock and peripheral configuration,
  including USB0 ULPI on MIO28-39 and active-low USB reset on MIO7.

Install the complete overlay with:

```bash
bash hardware/install_overlay.sh /path/to/hdl
```

The script refuses to overwrite an existing target unless
`Z7100_OVERWRITE_HDL_OVERLAY=1` is set.

The expected HDL revision and tool version are recorded in
[`UPSTREAM_VERSIONS.md`](../UPSTREAM_VERSIONS.md). The project selects
`xc7z100ffg900-2`.

Do not reuse the sample address map or reset/interrupt GPIO values blindly on a
different carrier.
