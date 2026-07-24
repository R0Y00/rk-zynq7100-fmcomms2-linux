SUMMARY = "IIO network discovery service for the RK-ZYNQ7100 FMCOMMS2 image"
DESCRIPTION = "Advertises the existing iiod TCP server through Avahi DNS-SD."
LICENSE = "CLOSED"

SRC_URI = "file://iio.service"

S = "${WORKDIR}"

RDEPENDS:${PN} = "avahi-daemon"

do_install() {
	install -d ${D}${sysconfdir}/avahi/services
	install -m 0644 ${WORKDIR}/iio.service \
		${D}${sysconfdir}/avahi/services/iio.service
}

FILES:${PN} = "${sysconfdir}/avahi/services/iio.service"
