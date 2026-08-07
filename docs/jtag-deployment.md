# JTAG deployment without an SD-card reader

[中文说明](jtag-deployment_zh.md)

JTAG is used only to transport an artifact into DDR. U-Boot performs all eMMC
and QSPI writes and read-back comparisons. This avoids TFTP and does not require
a direct Ethernet connection between the host and the board.

## Start the hardware server

Run the Vivado 2025.2 hardware server on Windows:

```powershell
hw_server -s tcp::3121
```

Use the Windows host address reachable from WSL, not WSL's `localhost`. Keep
U-Boot stopped at its prompt before each transfer.

Use PetaLinux's native Linux XSDB explicitly. A Windows Vivado installation
mounted under `/mnt` does not contain the Linux `rlwrap` binary:

```bash
XSDB="$PETALINUX/components/xsct/bin/xsdb"
LOADER=/path/to/repo/petalinux/jtag_load_data.tcl
HW_SERVER=TCP:<windows-host-ip>:3121
```

## Load an artifact into DDR

```bash
"$XSDB" "$LOADER" "$HW_SERVER" /path/to/artifact 0x10000000
```

Wait for `JTAG_DATA_LOAD_OK`. Large root filesystem images can take several
minutes and XSDB does not print progress while `dow -data` is running.

## Write the eMMC root filesystem

Calculate the byte and 512-byte block counts on the host:

```bash
size=$(stat -c '%s' out/qspi_emmc/rootfs.ext4)
printf 'bytes=0x%x blocks=0x%x\n' "$size" "$(((size + 511) / 512))"
```

After loading `rootfs.ext4` at `0x10000000`, replace `<blocks>` and `<bytes>`
with those printed values:

```text
mmc dev 1
mmc write 0x10000000 0x10 <blocks>
mmc read 0x20000000 0x10 <blocks>
cmp.b 0x10000000 0x20000000 <bytes>
```

Sector `0x10` is the validated start of eMMC partition 1 on this board. Check
`mmc part` before writing; a different partition table requires different
values.

## Write QSPI

The exact offsets and slot limits are generated in
`out/qspi_emmc/FLASH_LAYOUT.txt`. For each artifact, load it at `0x10000000`,
erase its complete slot, write the actual file size, then read back and compare:

```text
sf probe

# BOOT.BIN: offset 0x0, slot 0x1400000
sf erase 0x0 0x1400000
sf write 0x10000000 0x0 <BOOT.BIN-bytes>
sf read 0x20000000 0x0 <BOOT.BIN-bytes>
cmp.b 0x10000000 0x20000000 <BOOT.BIN-bytes>

# boot.scr: offset 0x1400000, slot 0x40000
sf erase 0x1400000 0x40000
sf write 0x10000000 0x1400000 <boot.scr-bytes>

# image.ub: offset 0x1440000, slot 0x2ac0000
sf erase 0x1440000 0x2ac0000
sf write 0x10000000 0x1440000 <image.ub-bytes>
```

Do not interrupt power while erasing or writing `BOOT.BIN`. Repeat the same
`sf read` plus `cmp.b` check for `boot.scr` and `image.ub` before resetting.

## Verify the persistent root filesystem

With the boot-mode pins set to QSPI, Linux should report:

```sh
cat /proc/cmdline
grep ' / ' /proc/mounts
df -h /
```

The command line must contain `root=/dev/mmcblk1p1`, and `/` must be an EXT4
filesystem reported as `/dev/root` or `/dev/mmcblk1p1`.
