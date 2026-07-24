SUMMARY = "Pluto-style USB composite gadget for RK-ZYNQ7100 FMCOMMS2"
DESCRIPTION = "Creates RNDIS networking, ACM serial, DHCP and a read-only information disk on PS USB0."
LICENSE = "CLOSED"

SRC_URI = "file://z7100-usb-gadget"

S = "${WORKDIR}"

inherit update-rc.d

INITSCRIPT_NAME = "z7100-usb-gadget"
INITSCRIPT_PARAMS = "start 95 2 3 4 5 . stop 10 0 1 6 ."

DEPENDS = "dosfstools-native mtools-native"
RDEPENDS:${PN} = "busybox dnsmasq"

do_compile() {
	rm -f ${B}/plutosdr-z7100.img ${B}/README.TXT
	dd if=/dev/zero of=${B}/plutosdr-z7100.img bs=1M count=8
	mkfs.vfat -n PLUTO_Z7100 ${B}/plutosdr-z7100.img
	printf '%s\n' \
		'PlutoSDR-compatible RK-ZYNQ7100 + AD-FMCOMMS2' \
		'' \
		'USB network address: 192.168.2.1' \
		'IIO service: ip:192.168.2.1 port 30431' \
		'This disk is informational and is not a firmware-update volume.' \
		> ${B}/README.TXT
	mcopy -i ${B}/plutosdr-z7100.img ${B}/README.TXT ::README.TXT
}

do_install() {
	install -d ${D}${sysconfdir}/init.d
	install -m 0755 ${WORKDIR}/z7100-usb-gadget \
		${D}${sysconfdir}/init.d/z7100-usb-gadget
	install -d ${D}${datadir}/z7100-usb-gadget
	install -m 0644 ${B}/plutosdr-z7100.img \
		${D}${datadir}/z7100-usb-gadget/plutosdr-z7100.img
}

FILES:${PN} = " \
	${sysconfdir}/init.d/z7100-usb-gadget \
	${datadir}/z7100-usb-gadget/plutosdr-z7100.img \
"
