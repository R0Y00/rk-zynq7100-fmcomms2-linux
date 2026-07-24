#!/bin/sh
set -eu

echo '=== kernel ==='
uname -a

echo '=== IIO devices ==='
found_iio=0
for dev in /sys/bus/iio/devices/iio:device*; do
	[ -e "$dev" ] || continue
	found_iio=1
	printf '%s: ' "$dev"
	cat "$dev/name"
done
[ "$found_iio" -eq 1 ] || echo 'no IIO devices found'

echo '=== relevant kernel messages ==='
dmesg | grep -Ei 'ad936|cf_axi|axi-dmac|dma-controller|iio' || true

echo '=== SPI devices ==='
ls -l /sys/bus/spi/devices 2>/dev/null || true

echo '=== libiio context ==='
if command -v iio_info >/dev/null 2>&1; then
	iio_info -s || true
else
	echo 'iio_info is not installed'
fi
