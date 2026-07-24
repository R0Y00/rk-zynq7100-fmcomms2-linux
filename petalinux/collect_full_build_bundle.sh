#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="${1:-$PWD}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT="${2:-${SCRIPT_DIR}/../out/z7100_petalinux_full_build.tar.gz}"
IMAGES_DIR="${PROJECT_ROOT}/images/linux"

[[ -f "${PROJECT_ROOT}/project-spec/configs/config" ]] || {
	echo "ERROR: not a PetaLinux project: ${PROJECT_ROOT}" >&2
	exit 1
}
[[ -d "${IMAGES_DIR}" ]] || {
	echo "ERROR: images/linux does not exist; run petalinux-build first" >&2
	exit 1
}

PROJECT_ROOT="$(cd "${PROJECT_ROOT}" && pwd)"
IMAGES_DIR="${PROJECT_ROOT}/images/linux"
mkdir -p "$(dirname "${OUTPUT}")"
TEMP_DIR="$(mktemp -d)"
trap 'rm -rf -- "${TEMP_DIR}"' EXIT
BUNDLE_DIR="${TEMP_DIR}/z7100_petalinux_full_build"
mkdir -p "${BUNDLE_DIR}"

cp "${PROJECT_ROOT}/project-spec/configs/config" \
	"${BUNDLE_DIR}/petalinux-project.config"
cp "${PROJECT_ROOT}/project-spec/configs/rootfs_config" \
	"${BUNDLE_DIR}/rootfs.config"
cp "${PROJECT_ROOT}/project-spec/meta-user/conf/petalinuxbsp.conf" \
	"${BUNDLE_DIR}/petalinuxbsp.conf"

for manifest in "${IMAGES_DIR}"/*.manifest; do
	[[ -e "${manifest}" ]] && cp "${manifest}" "${BUNDLE_DIR}/"
done

for small_file in system.dtb boot.scr u-boot.elf zynq_fsbl.elf; do
	[[ -f "${IMAGES_DIR}/${small_file}" ]] && \
		cp "${IMAGES_DIR}/${small_file}" "${BUNDLE_DIR}/"
done

if [[ -f "${IMAGES_DIR}/system.dtb" ]]; then
	dtc -I dtb -O dts -o "${BUNDLE_DIR}/system-final.dts" \
		"${IMAGES_DIR}/system.dtb"
fi

{
	echo "Build artifact inventory:"
	find "${IMAGES_DIR}" -maxdepth 1 -type f -printf '%f\t%s bytes\n' | sort
	echo
	echo "Key artifact SHA256:"
	for name in image.ub system.dtb zImage u-boot.elf zynq_fsbl.elf \
		system.bit boot.scr rootfs.cpio.gz.u-boot; do
		[[ -f "${IMAGES_DIR}/${name}" ]] && sha256sum "${IMAGES_DIR}/${name}"
	done
	echo
	echo "Required runtime packages from rootfs manifest:"
	manifest="$(find "${IMAGES_DIR}" -maxdepth 1 -type f -name '*.manifest' -print -quit)"
	if [[ -n "${manifest}" ]]; then
		grep -Ei '^(libiio|libad9361|pyadi|python3|avahi)' "${manifest}" || true
	else
		echo "No rootfs manifest found"
	fi
} > "${BUNDLE_DIR}/report.txt"

mkdir -p "$(dirname "${OUTPUT}")"
tar -czf "${OUTPUT}" -C "${TEMP_DIR}" z7100_petalinux_full_build

echo "Full-build validation bundle written to:"
echo "  ${OUTPUT}"
sha256sum "${OUTPUT}"
