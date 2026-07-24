FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# The generic ADI Zynq defconfig enables transceivers that are unrelated to
# FMCOMMS2.  At the pinned 2025.1 ADI kernel revision their external API
# headers are not present, so allowing them to build breaks the whole kernel.
SRC_URI += "file://z7100-fmcomms2.cfg"
