#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="${1:-$PWD}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT="${2:-${SCRIPT_DIR}/../out/z7100_petalinux_validation.tar.gz}"

[[ -f "${PROJECT_ROOT}/project-spec/configs/config" ]] || {
	echo "ERROR: not a PetaLinux project: ${PROJECT_ROOT}" >&2
	exit 1
}
[[ -f "${PROJECT_ROOT}/images/linux/system.dtb" ]] || {
	echo "ERROR: system.dtb has not been built" >&2
	exit 1
}

PROJECT_ROOT="$(cd "${PROJECT_ROOT}" && pwd)"
mkdir -p "$(dirname "${OUTPUT}")"
KERNEL_CONFIG="$(find "${PROJECT_ROOT}/build/tmp/work" \
	-path '*/linux-xlnx/*/*-build/.config' -print -quit)"
[[ -n "${KERNEL_CONFIG}" ]] || {
	echo "ERROR: final kernel .config was not found" >&2
	exit 1
}

TEMP_DIR="$(mktemp -d)"
trap 'rm -rf -- "${TEMP_DIR}"' EXIT
BUNDLE_DIR="${TEMP_DIR}/z7100_petalinux_validation"
mkdir -p "${BUNDLE_DIR}"

cp "${KERNEL_CONFIG}" "${BUNDLE_DIR}/kernel.config"
cp "${PROJECT_ROOT}/images/linux/system.dtb" "${BUNDLE_DIR}/system.dtb"
cp "${PROJECT_ROOT}/project-spec/configs/config" "${BUNDLE_DIR}/petalinux-project.config"
cp "${PROJECT_ROOT}/project-spec/meta-user/conf/petalinuxbsp.conf" \
	"${BUNDLE_DIR}/petalinuxbsp.conf"

dtc -I dtb -O dts -o "${BUNDLE_DIR}/system-final.dts" \
	"${PROJECT_ROOT}/images/linux/system.dtb"

{
	echo "Kernel config: ${KERNEL_CONFIG}"
	echo
	echo "Relevant kernel options:"
	grep -E '^(CONFIG_(AD9361|CF_AXI_ADC|AXI_DMAC|DMA_AXI_DMAC)=|# CONFIG_(ADRV9001|ADRV9025))' \
		"${KERNEL_CONFIG}" || true
	echo
	echo "Linux images:"
	ls -lh "${PROJECT_ROOT}/images/linux/system.dtb" \
		"${PROJECT_ROOT}/images/linux/zImage" 2>/dev/null || true
	echo
	echo "SHA256:"
	sha256sum "${PROJECT_ROOT}/images/linux/system.dtb" \
		"${PROJECT_ROOT}/images/linux/zImage" 2>/dev/null || true
} > "${BUNDLE_DIR}/report.txt"

mkdir -p "$(dirname "${OUTPUT}")"
tar -czf "${OUTPUT}" -C "${TEMP_DIR}" z7100_petalinux_validation

echo "Validation bundle written to:"
echo "  ${OUTPUT}"
sha256sum "${OUTPUT}"
