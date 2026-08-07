# 上板验证

[English](verification.md)

## 启动介质与持久化存储

在 U-Boot 提示符检查硬件选择的模式和两种存储设备：

```text
printenv modeboot
sf probe
mmc list
mmc dev 1
mmc info
mmc part
```

QSPI 启动时，`modeboot` 必须为 `qspiboot`，QSPI 应报告 64 MiB，`mmc1` 应识别为
板载 eMMC。Linux 启动后执行：

```sh
cat /proc/cmdline
grep ' / ' /proc/mounts
df -h /
```

QSPI/eMMC 部署的命令行必须包含 `root=/dev/mmcblk1p1`，并把 `/` 以 EXT4 挂载
到 `/dev/root` 或 `/dev/mmcblk1p1`。如果显示 `rootfs / rootfs`，说明当前仍在使用
initramfs，不能算完成了 eMMC 持久化启动验证。

## IIO 枚举

```sh
for d in /sys/bus/iio/devices/iio:device*; do
	echo -n "$d : "
	cat "$d/name"
done
iio_info -s
dmesg | grep -Ei 'ad9361|cf_axi|axi-dmac|dmac'
```

应当至少看到 `ad9361-phy`、`cf-ad9361-lpc` 和
`cf-ad9361-dds-core-lpc`。

## RX DMA 采集

```sh
iio_readdev -T 5000 -b 4096 -s 16384 \
	cf-ad9361-lpc voltage0 voltage1 voltage2 voltage3 > /tmp/rx.bin
wc -c /tmp/rx.bin
grep -Ei 'dmac|7c400000|7c420000' /proc/interrupts
```

采集文件应为 131072 字节，并且 RX DMAC 中断计数应当增加。

## USB

```sh
cat /sys/class/udc/ci_hdrc.0/state
cat /sys/class/udc/ci_hdrc.0/current_speed
ip -br addr show usb0
mount | grep iio_ffs
ps | grep '[i]iod'
```

板卡地址为 `192.168.2.1`，主机通过 DHCP 获得
`192.168.2.10` 到 `192.168.2.20` 范围内的地址。

网络 libiio URI：

```text
ip:192.168.2.1
```

直接 USB libiio 需要启用了 FunctionFS 的系统镜像和兼容的主机端 libiio。
