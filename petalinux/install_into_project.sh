#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="${1:-$PWD}"
BUNDLE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FILES_DIR="${BUNDLE_DIR}/files"
META_ADI_URL="${META_ADI_URL:-https://github.com/analogdevicesinc/meta-adi.git}"
META_ADI_REV="${META_ADI_REV:-10578f90e0fb521279aed64c69271eb3b6448cb3}"
META_ADI_DEST="${META_ADI_DEST:-${HOME}/work/layers/meta-adi}"

fail() {
	echo "ERROR: $*" >&2
	exit 1
}

[[ -n "${PETALINUX:-}" ]] || fail "PetaLinux environment is not loaded; source settings.sh first"
[[ -f "${PROJECT_ROOT}/project-spec/configs/config" ]] || fail "not a PetaLinux project: ${PROJECT_ROOT}"
[[ -f "${FILES_DIR}/zynq-z7100-fmcomms2.dts" ]] || fail "bundle files are incomplete"
command -v git >/dev/null 2>&1 || fail "git is required to obtain meta-adi"

PROJECT_ROOT="$(cd "${PROJECT_ROOT}" && pwd)"
echo "Installing RK-ZYNQ7100 FMCOMMS2 port into:"
echo "  ${PROJECT_ROOT}"

if [[ ! -d "${META_ADI_DEST}/meta-adi-xilinx" ]]; then
	mkdir -p "$(dirname "${META_ADI_DEST}")"
	git clone --no-checkout "${META_ADI_URL}" "${META_ADI_DEST}"
	git -C "${META_ADI_DEST}" fetch --depth 1 origin "${META_ADI_REV}"
	git -C "${META_ADI_DEST}" checkout --detach FETCH_HEAD
	echo "Cloned tested meta-adi revision to:"
	echo "  ${META_ADI_DEST}"
else
	ACTUAL_META_ADI_REV="$(git -C "${META_ADI_DEST}" rev-parse HEAD 2>/dev/null || true)"
	if [[ "${ACTUAL_META_ADI_REV}" != "${META_ADI_REV}" &&
	      "${Z7100_ALLOW_UNPINNED_META_ADI:-0}" != "1" ]]; then
		fail "meta-adi revision mismatch: expected ${META_ADI_REV}, found ${ACTUAL_META_ADI_REV:-unknown}; set Z7100_ALLOW_UNPINNED_META_ADI=1 to override"
	fi
	echo "Using existing meta-adi layer:"
	echo "  ${META_ADI_DEST}"
fi

DT_RECIPE_DIR="${PROJECT_ROOT}/project-spec/meta-user/recipes-bsp/device-tree-z7100"
mkdir -p "${DT_RECIPE_DIR}/files"
cp "${FILES_DIR}/device-tree.bbappend" "${DT_RECIPE_DIR}/device-tree.bbappend"
cp "${FILES_DIR}/zynq-z7100-fmcomms2.dts" "${DT_RECIPE_DIR}/files/"
cp "${FILES_DIR}/pl-delete-nodes-zynq-z7100-fmcomms2.dtsi" "${DT_RECIPE_DIR}/files/"

KERNEL_RECIPE_DIR="${PROJECT_ROOT}/project-spec/meta-user/recipes-kernel/linux-z7100"
mkdir -p "${KERNEL_RECIPE_DIR}/files"
cp "${FILES_DIR}/linux-xlnx_%.bbappend" "${KERNEL_RECIPE_DIR}/linux-xlnx_%.bbappend"
cp "${FILES_DIR}/z7100-fmcomms2.cfg" "${KERNEL_RECIPE_DIR}/files/"

DISCOVERY_RECIPE_DIR="${PROJECT_ROOT}/project-spec/meta-user/recipes-connectivity/z7100-iio-discovery"
mkdir -p "${DISCOVERY_RECIPE_DIR}/files"
cp "${FILES_DIR}/z7100-iio-discovery.bb" "${DISCOVERY_RECIPE_DIR}/z7100-iio-discovery.bb"
cp "${FILES_DIR}/iio.service" "${DISCOVERY_RECIPE_DIR}/files/iio.service"

USB_GADGET_RECIPE_DIR="${PROJECT_ROOT}/project-spec/meta-user/recipes-connectivity/z7100-usb-gadget"
mkdir -p "${USB_GADGET_RECIPE_DIR}/files"
cp "${FILES_DIR}/z7100-usb-gadget.bb" "${USB_GADGET_RECIPE_DIR}/z7100-usb-gadget.bb"
cp "${FILES_DIR}/z7100-usb-gadget" "${USB_GADGET_RECIPE_DIR}/files/z7100-usb-gadget"

CONFIG_FILE="${PROJECT_ROOT}/project-spec/configs/config"
LAYER_PATH="${META_ADI_DEST}/meta-adi-xilinx"
if grep -q '^CONFIG_USER_LAYER_0=' "${CONFIG_FILE}"; then
	sed -i "s|^CONFIG_USER_LAYER_0=.*|CONFIG_USER_LAYER_0=\"${LAYER_PATH}\"|" "${CONFIG_FILE}"
else
	echo >> "${CONFIG_FILE}"
	echo "CONFIG_USER_LAYER_0=\"${LAYER_PATH}\"" >> "${CONFIG_FILE}"
fi

BSP_CONF="${PROJECT_ROOT}/project-spec/meta-user/conf/petalinuxbsp.conf"
if ! grep -q '^# BEGIN Z7100_FMCOMMS2_PORT$' "${BSP_CONF}"; then
	cat >> "${BSP_CONF}" <<'EOF'

# BEGIN Z7100_FMCOMMS2_PORT
KERNEL_DTB = "zynq-z7100-fmcomms2"
# Pin the ADI 6.12 kernel revision used by the tested meta-adi checkout.
SRCREV:pn-linux-xlnx = "ec1bbe510ba6764423efea7738f0feca8d0b4fb1"
# END Z7100_FMCOMMS2_PORT
EOF
fi

if ! grep -q '^# BEGIN ADI_SOURCE_PINS$' "${BSP_CONF}"; then
	cat >> "${BSP_CONF}" <<'EOF'

# BEGIN ADI_SOURCE_PINS
# meta-adi uses AUTOREV online. Pin its tested revisions so that upstream
# changes cannot invalidate checksums or break a reproducible build.
SRCREV:pn-fru-tools = "e98eae11db567c8c8b8076998a68ac8467e52646"
SRCREV:pn-jesd-status = "960dbda7402c2fcc854dc830372eecb7b469ed67"
SRCREV:pn-libad9361-iio = "2264074505ad4911155c815104292c6fbf98f62c"
SRCREV:pn-libiio = "ba74e6c53007925ff714ed28a258b5aebf6a3ad4"
SRCREV:pn-pyadi-iio = "6b33acdfdb9910e89d85243fd584c136142587a6"
SRCREV:pn-adrv9009-zu11eg-fan-control = "e00aed02214146e61c9087a57b2918b48efeabde"
# END ADI_SOURCE_PINS
EOF
fi

if ! grep -q '^# BEGIN Z7100_IMAGE_TRIM$' "${BSP_CONF}"; then
	cat >> "${BSP_CONF}" <<'EOF'

# BEGIN Z7100_IMAGE_TRIM
# These packages are globally enabled by meta-adi but are unrelated to an
# AD9361 LVDS design: no JESD204 link, no FMC FRU management requirement, and
# no ADRV9009-ZU11EG fan controller.
IMAGE_INSTALL:remove = "fru-tools jesd-status adrv9009-zu11eg-fan-control"
# END Z7100_IMAGE_TRIM
EOF
fi

if ! grep -q '^# BEGIN Z7100_SDRPP_DISCOVERY$' "${BSP_CONF}"; then
	cat >> "${BSP_CONF}" <<'EOF'

# BEGIN Z7100_SDRPP_DISCOVERY
IMAGE_INSTALL:append = " z7100-iio-discovery"
# END Z7100_SDRPP_DISCOVERY
EOF
fi

if ! grep -q '^# BEGIN Z7100_USB_GADGET$' "${BSP_CONF}"; then
	cat >> "${BSP_CONF}" <<'EOF'

# BEGIN Z7100_USB_GADGET
IMAGE_INSTALL:append = " z7100-usb-gadget"
# END Z7100_USB_GADGET
EOF
fi

cd "${PROJECT_ROOT}"
petalinux-config --silentconfig

# system-user.dtsi is included last by the PetaLinux/meta-adi flow.  Put the
# DMAC channel topology there as well so generated top-level DTS replacements
# cannot discard it. Preserve any existing user additions.
SYSTEM_USER_DTS="${PROJECT_ROOT}/project-spec/meta-user/recipes-bsp/device-tree/files/system-user.dtsi"
mkdir -p "$(dirname "${SYSTEM_USER_DTS}")"
touch "${SYSTEM_USER_DTS}"
sed -i '/BEGIN Z7100_FMCOMMS2_DMAC_CHANNELS/,/END Z7100_FMCOMMS2_DMAC_CHANNELS/d' "${SYSTEM_USER_DTS}"
cat "${FILES_DIR}/system-user-dmac-channels.dtsi" >> "${SYSTEM_USER_DTS}"

# Configure one persistent build whose boot script selects SD or QSPI/eMMC at
# runtime. Packaging, not compilation, determines the deployment medium.
bash "${BUNDLE_DIR}/configure_universal_boot.sh" "${PROJECT_ROOT}"

echo
echo "Port files installed successfully."
echo "Next validation commands:"
echo "  petalinux-build -c device-tree"
echo "  petalinux-build -c u-boot"
