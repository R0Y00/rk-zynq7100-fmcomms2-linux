# RK-ZYNQ7100 universal SD/QSPI boot script
# One image.ub and rootfs.ext4 build supports both deployment methods.

setenv fit_addr 0x10000000
setenv common_bootargs 'console=ttyPS0,115200 earlycon rootwait rw'

# Follow the Zynq boot-mode pins.  An inserted SD card must not override a
# QSPI-selected production boot.
if test "${modeboot}" = "sdboot"; then
	if mmc dev 0; then
		if fatload mmc 0:1 ${fit_addr} image.ub; then
			if ext4ls mmc 0:2 /; then
				setenv bootargs "${common_bootargs} root=/dev/mmcblk0p2"
			else
				setenv bootargs "${common_bootargs} root=/dev/mmcblk1p1"
			fi
			echo "Boot mode sdboot: image.ub from SD0 with: ${bootargs}"
			bootm ${fit_addr}
		fi
	fi
	echo "ERROR: sdboot selected but SD0 has no bootable image.ub"
fi

if test "${modeboot}" = "qspiboot"; then
	if sf probe 0 0 0; then
		sf read ${fit_addr} 0x1440000 0x2ac0000
		setenv bootargs "${common_bootargs} root=/dev/mmcblk1p1"
		echo "Boot mode qspiboot: image.ub from QSPI with: ${bootargs}"
		bootm ${fit_addr}
	fi
	echo "ERROR: qspiboot selected but QSPI image.ub is unavailable"
fi

echo "ERROR: unsupported modeboot=${modeboot}"
