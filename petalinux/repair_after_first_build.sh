#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="${1:-$PWD}"
BUNDLE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FILES_DIR="${BUNDLE_DIR}/files"

[[ -n "${PETALINUX:-}" ]] || { echo "ERROR: source PetaLinux settings.sh first" >&2; exit 1; }
[[ -f "${PROJECT_ROOT}/project-spec/configs/config" ]] || { echo "ERROR: not a PetaLinux project" >&2; exit 1; }
PROJECT_ROOT="$(cd "${PROJECT_ROOT}" && pwd)"

# Remove only the obsolete append installed by the first revision of this bundle.
rm -f "${PROJECT_ROOT}/project-spec/meta-user/recipes-bsp/device-tree/device-tree_%.bbappend"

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

BSP_CONF="${PROJECT_ROOT}/project-spec/meta-user/conf/petalinuxbsp.conf"
if ! grep -q '^# BEGIN ADI_SOURCE_PINS$' "${BSP_CONF}"; then
	cat >> "${BSP_CONF}" <<'EOF'

# BEGIN ADI_SOURCE_PINS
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

SYSTEM_USER_DTS="${PROJECT_ROOT}/project-spec/meta-user/recipes-bsp/device-tree/files/system-user.dtsi"
mkdir -p "$(dirname "${SYSTEM_USER_DTS}")"
touch "${SYSTEM_USER_DTS}"
sed -i '/BEGIN Z7100_FMCOMMS2_DMAC_CHANNELS/,/END Z7100_FMCOMMS2_DMAC_CHANNELS/d' "${SYSTEM_USER_DTS}"
cat "${FILES_DIR}/system-user-dmac-channels.dtsi" >> "${SYSTEM_USER_DTS}"

bash "${BUNDLE_DIR}/configure_universal_boot.sh" "${PROJECT_ROOT}"

echo "Repair applied. DMAC, QSPI, eMMC and PlutoSDR-compatible IIO fixes are installed."
echo "Universal one-build SD/QSPI boot is configured."
echo "Rebuild device-tree and U-Boot before packaging both deployment bundles."
