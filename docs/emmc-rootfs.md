# eMMC root filesystem plan

[中文说明](emmc-rootfs_zh.md)

The validated carrier exposes:

- `mmcblk0`: removable SD card used by the Zynq-7000 BootROM
- `mmcblk1`: 8 GiB on-board eMMC

The current release uses an initramfs (`root=/dev/ram0`). A future persistent
layout should keep `BOOT.BIN`, `boot.scr` and `image.ub` on SD0 and use an ext4
root filesystem on `/dev/mmcblk1p1`:

```text
root=/dev/mmcblk1p1 rootwait rw
```

Migrating is destructive to the eMMC partition. Back up and verify the device
identity before writing an ext4 image. This migration is documented but is not
yet part of the validated release procedure.
