FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append:zynq = " \
    file://zynq-z7100-fmcomms2.dts \
    file://pl-delete-nodes-zynq-z7100-fmcomms2.dtsi \
"

# This board is custom, so its top-level DTS is supplied by meta-user rather
# than taken from the ADI kernel's list of supported carrier boards.
KERNEL_DTB_PATH = "${WORKDIR}"
