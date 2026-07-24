# eMMC 根文件系统规划

[English](emmc-rootfs.md)

已验证的 RK-ZYNQ7100 存储设备为：

- `mmcblk0`：Zynq-7000 BootROM 使用的外置 SD 卡。
- `mmcblk1`：板载 8 GiB eMMC。

当前发行版使用 initramfs，启动参数为 `root=/dev/ram0`。后续持久化方案应在
SD0 保留 `BOOT.BIN`、`boot.scr` 和 `image.ub`，并把 ext4 根文件系统放到
`/dev/mmcblk1p1`：

```text
root=/dev/mmcblk1p1 rootwait rw
```

写入 ext4 镜像会破坏 eMMC 分区中的原有数据。操作前必须备份并再次确认设备
编号。目前此方案已经完成规划，但尚未列入正式验证过的发行流程。
