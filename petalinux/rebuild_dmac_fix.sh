#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="${1:-$PWD}"
BUNDLE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OLD_DTB_SHA="cf087a01910dafdae2f94e7c17c3c94b220e13d0366f49c784b230fbecaf2d57"

[[ -n "${PETALINUX:-}" ]] || {
	echo "ERROR: source the PetaLinux 2025.2 settings.sh first" >&2
	exit 1
}
[[ -f "${PROJECT_ROOT}/project-spec/configs/config" ]] || {
	echo "ERROR: not a PetaLinux project: ${PROJECT_ROOT}" >&2
	exit 1
}

PROJECT_ROOT="$(cd "${PROJECT_ROOT}" && pwd)"
cd "${PROJECT_ROOT}"

bash "${BUNDLE_DIR}/repair_after_first_build.sh" "${PROJECT_ROOT}"

INSTALLED_DTS="${PROJECT_ROOT}/project-spec/meta-user/recipes-bsp/device-tree-z7100/files/zynq-z7100-fmcomms2.dts"
grep -q 'adi,channels' "${INSTALLED_DTS}" || {
	echo "ERROR: installed DTS does not contain the DMAC channel fix" >&2
	exit 1
}
SYSTEM_USER_DTS="${PROJECT_ROOT}/project-spec/meta-user/recipes-bsp/device-tree/files/system-user.dtsi"
grep -q 'BEGIN Z7100_FMCOMMS2_DMAC_CHANNELS' "${SYSTEM_USER_DTS}" || {
	echo "ERROR: system-user.dtsi does not contain the guarded DMAC overlay" >&2
	exit 1
}
grep -q 'interrupts = <0 57 4>;' "${SYSTEM_USER_DTS}" || {
	echo "ERROR: system-user.dtsi does not contain the corrected RX DMAC IRQ" >&2
	exit 1
}
grep -q 'interrupts = <0 56 4>;' "${SYSTEM_USER_DTS}" || {
	echo "ERROR: system-user.dtsi does not contain the corrected TX DMAC IRQ" >&2
	exit 1
}
grep -q 'flash0: flash@0' "${SYSTEM_USER_DTS}" || {
	echo "ERROR: system-user.dtsi does not contain the QSPI SPI-NOR child" >&2
	exit 1
}
grep -q 'non-removable;' "${SYSTEM_USER_DTS}" || {
	echo "ERROR: system-user.dtsi does not mark SDHCI1 as soldered-down eMMC" >&2
	exit 1
}

# Invalidate only the device-tree recipe. The earlier image stayed unchanged
# because an old shared-state result was restored after the source update.
petalinux-build -c device-tree -x cleansstate
petalinux-build -c device-tree

FINAL_DTS="$(mktemp)"
trap 'rm -f -- "${FINAL_DTS}"' EXIT
dtc -I dtb -O dts -o "${FINAL_DTS}" images/linux/system.dtb

CHANNEL_COUNT="$(grep -c 'adi,channels' "${FINAL_DTS}" || true)"
[[ "${CHANNEL_COUNT}" -eq 2 ]] || {
	echo "ERROR: final system.dtb has ${CHANNEL_COUNT} adi,channels nodes; expected 2" >&2
	exit 1
}

grep -A12 'dma-controller@7c400000' "${FINAL_DTS}" | grep -q 'interrupts = <0x00 0x39 0x04>' || {
	echo "ERROR: final system.dtb does not map RX DMAC to GIC 89 (specifier 57)" >&2
	exit 1
}
grep -A12 'dma-controller@7c420000' "${FINAL_DTS}" | grep -q 'interrupts = <0x00 0x38 0x04>' || {
	echo "ERROR: final system.dtb does not map TX DMAC to GIC 88 (specifier 56)" >&2
	exit 1
}

grep -A16 'spi@e000d000' "${FINAL_DTS}" | grep -q 'flash@0' || {
	echo "ERROR: final system.dtb does not contain the QSPI SPI-NOR child" >&2
	exit 1
}
grep -A16 'mmc@e0101000' "${FINAL_DTS}" | grep -q 'non-removable' || {
	echo "ERROR: final system.dtb does not identify SDHCI1 as eMMC" >&2
	exit 1
}

NEW_DTB_SHA="$(sha256sum images/linux/system.dtb | awk '{print $1}')"
[[ "${NEW_DTB_SHA}" != "${OLD_DTB_SHA}" ]] || {
	echo "ERROR: system.dtb is still the old build (${OLD_DTB_SHA})" >&2
	exit 1
}

echo "Verified final DTB contains the DMAC fixes, QSPI flash and eMMC properties."
echo "New system.dtb SHA256: ${NEW_DTB_SHA}"

# U-Boot embeds its own control DTB.  Force it to consume the updated
# system-user.dtsi instead of restoring the earlier controller-only QSPI DTB.
petalinux-build -c u-boot -x cleansstate
petalinux-build -c u-boot

petalinux-build
bash "${BUNDLE_DIR}/package_all_boot.sh" "${PROJECT_ROOT}"

echo
echo "DMAC/QSPI/eMMC fixes rebuilt and packaged successfully."
echo "The same build was packaged for both SD and QSPI/eMMC deployment."
