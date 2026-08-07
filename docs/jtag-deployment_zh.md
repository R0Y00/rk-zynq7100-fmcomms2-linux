# 无读卡器时通过 JTAG 部署

[English](jtag-deployment.md)

JTAG 只负责把文件传输到 DDR，真正的 eMMC/QSPI 写入和读回比较都由 U-Boot
完成。该方法不依赖 TFTP，也不要求电脑与开发板直连网线。

## 启动硬件服务器

在 Windows 的 Vivado 2025.2 命令环境运行：

```powershell
hw_server -s tcp::3121
```

WSL 应使用能够访问 Windows 主机的地址，不能直接使用 WSL 的 `localhost`。每次
传输前让开发板停在 U-Boot 提示符。

明确使用 PetaLinux 自带的 Linux XSDB。挂载到 `/mnt` 的 Windows Vivado 不包含
Linux 版 `rlwrap`：

```bash
XSDB="$PETALINUX/components/xsct/bin/xsdb"
LOADER=/path/to/repo/petalinux/jtag_load_data.tcl
HW_SERVER=TCP:<Windows主机地址>:3121
```

## 把文件加载到 DDR

```bash
"$XSDB" "$LOADER" "$HW_SERVER" /path/to/artifact 0x10000000
```

等待 `JTAG_DATA_LOAD_OK`。大容量 rootfs 可能需要数分钟，`dow -data` 期间 XSDB
不会持续显示进度。

## 写入 eMMC 根文件系统

先在主机计算字节数和 512 字节块数：

```bash
size=$(stat -c '%s' out/qspi_emmc/rootfs.ext4)
printf 'bytes=0x%x blocks=0x%x\n' "$size" "$(((size + 511) / 512))"
```

把 `rootfs.ext4` 加载到 `0x10000000` 后，将下列 `<blocks>` 和 `<bytes>` 替换为
刚才输出的数值：

```text
mmc dev 1
mmc write 0x10000000 0x10 <blocks>
mmc read 0x20000000 0x10 <blocks>
cmp.b 0x10000000 0x20000000 <bytes>
```

`0x10` 是本开发板已经验证的 eMMC 第一分区起始扇区。写入前必须用 `mmc part`
核对；如果分区表不同，不能沿用这个数值。

## 写入 QSPI

准确偏移和空间上限由 `out/qspi_emmc/FLASH_LAYOUT.txt` 生成。每次把一个文件加载
到 `0x10000000`，擦除完整槽位，按文件实际大小写入，再读回比较：

```text
sf probe

# BOOT.BIN：偏移 0x0，槽位 0x1400000
sf erase 0x0 0x1400000
sf write 0x10000000 0x0 <BOOT.BIN字节数>
sf read 0x20000000 0x0 <BOOT.BIN字节数>
cmp.b 0x10000000 0x20000000 <BOOT.BIN字节数>

# boot.scr：偏移 0x1400000，槽位 0x40000
sf erase 0x1400000 0x40000
sf write 0x10000000 0x1400000 <boot.scr字节数>

# image.ub：偏移 0x1440000，槽位 0x2ac0000
sf erase 0x1440000 0x2ac0000
sf write 0x10000000 0x1440000 <image.ub字节数>
```

擦写 `BOOT.BIN` 时严禁断电。复位前，对 `boot.scr` 和 `image.ub` 同样执行
`sf read` 与 `cmp.b` 检查。

## 验证持久化根文件系统

启动拨码设为 QSPI 后，在 Linux 中执行：

```sh
cat /proc/cmdline
grep ' / ' /proc/mounts
df -h /
```

内核命令行必须包含 `root=/dev/mmcblk1p1`，根目录必须是 EXT4，设备显示为
`/dev/root` 或 `/dev/mmcblk1p1`。
