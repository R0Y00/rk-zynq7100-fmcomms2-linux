# 上板验证

[English](verification.md)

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
