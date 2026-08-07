# Target verification

[中文说明](verification_zh.md)

## Boot source and persistent storage

At the U-Boot prompt, confirm the hardware-selected mode and both storage
devices:

```text
printenv modeboot
sf probe
mmc list
mmc dev 1
mmc info
mmc part
```

For QSPI boot, `modeboot` must be `qspiboot`, QSPI must report 64 MiB, and
`mmc1` must report the on-board eMMC. After Linux starts:

```sh
cat /proc/cmdline
grep ' / ' /proc/mounts
df -h /
```

The QSPI/eMMC deployment must contain `root=/dev/mmcblk1p1` and mount `/` as
EXT4 from `/dev/root` or `/dev/mmcblk1p1`. A line such as `rootfs / rootfs`
means an initramfs is still active and does not validate persistent eMMC boot.

## IIO enumeration

```sh
for d in /sys/bus/iio/devices/iio:device*; do
	echo -n "$d : "
	cat "$d/name"
done
iio_info -s
dmesg | grep -Ei 'ad9361|cf_axi|axi-dmac|dmac'
```

Expected IIO devices include `ad9361-phy`, `cf-ad9361-lpc` and
`cf-ad9361-dds-core-lpc`.

## RX DMA capture

```sh
iio_readdev -T 5000 -b 4096 -s 16384 \
	cf-ad9361-lpc voltage0 voltage1 voltage2 voltage3 > /tmp/rx.bin
wc -c /tmp/rx.bin
grep -Ei 'dmac|7c400000|7c420000' /proc/interrupts
```

The capture size should be 131072 bytes and the RX DMAC interrupt counter
should increase.

## USB

```sh
cat /sys/class/udc/ci_hdrc.0/state
cat /sys/class/udc/ci_hdrc.0/current_speed
ip -br addr show usb0
mount | grep iio_ffs
ps | grep '[i]iod'
```

The validated host address is obtained by DHCP in `192.168.2.10/24` through
`192.168.2.20/24`; the board is `192.168.2.1`.

Network libiio uses:

```text
ip:192.168.2.1
```

Direct USB libiio requires the FunctionFS-enabled image and a compatible host
libiio installation.
