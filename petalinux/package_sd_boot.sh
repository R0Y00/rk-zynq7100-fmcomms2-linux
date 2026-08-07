#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="${1:-$PWD}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="${2:-${SCRIPT_DIR}/../out/sd_boot}"
IMAGES_DIR="${PROJECT_ROOT}/images/linux"
XSA_FILE="${PROJECT_ROOT}/project-spec/hw-description/system.xsa"
BOOT_CMD="${SCRIPT_DIR}/files/z7100-universal-boot.cmd"

[[ -n "${PETALINUX:-}" ]] || {
	echo "ERROR: source the PetaLinux 2025.2 settings.sh first" >&2
	exit 1
}

grep -q '^CONFIG_SUBSYSTEM_ROOTFS_EXT4=y$' "${PROJECT_ROOT}/project-spec/configs/config" || {
	echo "ERROR: run configure_universal_boot.sh and rebuild first" >&2
	exit 1
}
[[ -f "${BOOT_CMD}" ]] || { echo "ERROR: missing ${BOOT_CMD}" >&2; exit 1; }
command -v mkimage >/dev/null 2>&1 || {
	echo "ERROR: mkimage is unavailable; source the PetaLinux settings.sh first" >&2
	exit 1
}

# PetaLinux may leave images/linux/system.bit untouched when only the XSA is
# refreshed.  Always package the single bitstream embedded in the active XSA.
if [[ -f "${XSA_FILE}" ]]; then
	mapfile -t XSA_BITS < <(unzip -Z1 "${XSA_FILE}" | grep -E '\.bit$')
	[[ "${#XSA_BITS[@]}" -eq 1 ]] || {
		echo "ERROR: expected exactly one bitstream in ${XSA_FILE}" >&2
		exit 1
	}
	TEMP_BIT="$(mktemp "${IMAGES_DIR}/system.bit.XXXXXX")"
	trap 'rm -f "${TEMP_BIT:-}"' EXIT
	unzip -p "${XSA_FILE}" "${XSA_BITS[0]}" > "${TEMP_BIT}"
	[[ -s "${TEMP_BIT}" ]] || {
		echo "ERROR: bitstream extraction from ${XSA_FILE} failed" >&2
		exit 1
	}
	mv -f "${TEMP_BIT}" "${IMAGES_DIR}/system.bit"
	trap - EXIT
	echo "Synchronized system.bit from XSA entry: ${XSA_BITS[0]}"
fi

for required in zynq_fsbl.elf system.bit u-boot.elf image.ub rootfs.ext4; do
	[[ -f "${IMAGES_DIR}/${required}" ]] || {
		echo "ERROR: missing ${IMAGES_DIR}/${required}" >&2
		exit 1
	}
done

# Replace the PetaLinux media-specific script with the repository's universal
# runtime selector. It follows modeboot so an inserted SD cannot override QSPI.
mkimage -A arm -T script -C none -n "RK-ZYNQ7100 universal boot" \
	-d "${BOOT_CMD}" "${IMAGES_DIR}/boot.scr"

PROJECT_ROOT="$(cd "${PROJECT_ROOT}" && pwd)"
IMAGES_DIR="${PROJECT_ROOT}/images/linux"

cd "${PROJECT_ROOT}"
petalinux-package boot \
	--format BIN \
	--fsbl "${IMAGES_DIR}/zynq_fsbl.elf" \
	--fpga "${IMAGES_DIR}/system.bit" \
	--u-boot "${IMAGES_DIR}/u-boot.elf" \
	--output "${IMAGES_DIR}/BOOT.BIN" \
	--force

[[ -s "${IMAGES_DIR}/BOOT.BIN" ]] || {
	echo "ERROR: BOOT.BIN was not generated" >&2
	exit 1
}

mkdir -p "${OUTPUT_DIR}"
cp "${IMAGES_DIR}/BOOT.BIN" "${OUTPUT_DIR}/BOOT.BIN"
cp "${IMAGES_DIR}/image.ub" "${OUTPUT_DIR}/image.ub"
cp "${IMAGES_DIR}/boot.scr" "${OUTPUT_DIR}/boot.scr"
cp "${IMAGES_DIR}/system.dtb" "${OUTPUT_DIR}/system.dtb"
cp "${IMAGES_DIR}/rootfs.ext4" "${OUTPUT_DIR}/rootfs.ext4"

{
	echo "RK-ZYNQ7100 + FMCOMMS2 SD boot files"
	echo "Generated: $(date --iso-8601=seconds)"
	echo
	(
		cd "${OUTPUT_DIR}"
		ls -lh BOOT.BIN boot.scr image.ub system.dtb rootfs.ext4
	)
} > "${OUTPUT_DIR}/MANIFEST.txt"

(
	cd "${OUTPUT_DIR}"
	sha256sum BOOT.BIN boot.scr image.ub system.dtb rootfs.ext4 \
		> SHA256SUMS.txt
)

echo "SD boot files written to:"
echo "  ${OUTPUT_DIR}"
cat "${OUTPUT_DIR}/MANIFEST.txt"
