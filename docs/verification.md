# Target verification

[中文说明](verification_zh.md)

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
