#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="${1:-$PWD}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="${2:-${SCRIPT_DIR}/../out/qspi_emmc}"
COMMON_BUNDLE="${3:-}"
IMAGES_DIR="${PROJECT_ROOT}/images/linux"
CONFIG_FILE="${PROJECT_ROOT}/project-spec/configs/config"

fail() {
	echo "ERROR: $*" >&2
	exit 1
}

[[ -n "${PETALINUX:-}" ]] || fail "source the PetaLinux settings.sh first"
[[ -f "${CONFIG_FILE}" ]] || fail "not a PetaLinux project: ${PROJECT_ROOT}"
grep -q '^CONFIG_SUBSYSTEM_ROOTFS_EXT4=y$' "${CONFIG_FILE}" ||
	fail "run configure_universal_boot.sh and rebuild first"

TEMP_OUTPUT=""
if [[ -z "${COMMON_BUNDLE}" ]]; then
	TEMP_OUTPUT="$(mktemp -d)"
	trap 'rm -rf -- "${TEMP_OUTPUT}"' EXIT
	bash "${SCRIPT_DIR}/package_sd_boot.sh" "${PROJECT_ROOT}" "${TEMP_OUTPUT}"
	COMMON_BUNDLE="${TEMP_OUTPUT}"
fi

for required in BOOT.BIN boot.scr image.ub system.dtb rootfs.ext4; do
	[[ -s "${COMMON_BUNDLE}/${required}" ]] || fail "missing ${COMMON_BUNDLE}/${required}"
done
[[ -s "${IMAGES_DIR}/rootfs.tar.gz" ]] || fail "missing ${IMAGES_DIR}/rootfs.tar.gz"

BOOT_OFFSET=0x0000000
BOOT_LIMIT=0x1400000
SCRIPT_OFFSET=0x1400000
SCRIPT_LIMIT=0x40000
FIT_OFFSET=0x1440000
FIT_LIMIT=0x2AC0000

BOOT_SIZE="$(stat -c '%s' "${COMMON_BUNDLE}/BOOT.BIN")"
SCRIPT_SIZE="$(stat -c '%s' "${COMMON_BUNDLE}/boot.scr")"
FIT_SIZE="$(stat -c '%s' "${COMMON_BUNDLE}/image.ub")"
(( BOOT_SIZE <= BOOT_LIMIT )) || fail "BOOT.BIN exceeds the 20-MiB QSPI slot"
(( SCRIPT_SIZE <= SCRIPT_LIMIT )) || fail "boot.scr exceeds the 256-KiB QSPI slot"
(( FIT_SIZE <= FIT_LIMIT )) || fail "image.ub exceeds the QSPI FIT slot; the universal build must not contain initramfs"

mkdir -p "${OUTPUT_DIR}"
cp "${COMMON_BUNDLE}/BOOT.BIN" "${OUTPUT_DIR}/BOOT.BIN"
cp "${COMMON_BUNDLE}/boot.scr" "${OUTPUT_DIR}/boot.scr"
cp "${COMMON_BUNDLE}/image.ub" "${OUTPUT_DIR}/image.ub"
cp "${COMMON_BUNDLE}/system.dtb" "${OUTPUT_DIR}/system.dtb"
cp "${COMMON_BUNDLE}/rootfs.ext4" "${OUTPUT_DIR}/rootfs.ext4"
cp "${IMAGES_DIR}/rootfs.tar.gz" "${OUTPUT_DIR}/rootfs.tar.gz"

cat > "${OUTPUT_DIR}/FLASH_LAYOUT.txt" <<EOF
RK-ZYNQ7100 QSPI + eMMC deployment

QSPI (64 MiB, dual-parallel W25Q256):
  0x0000000  BOOT.BIN   max 0x1400000
  0x1400000  boot.scr   max 0x0040000
  0x1440000  image.ub   max 0x2ac0000
  0x3f00000  reserved   size 0x0100000

eMMC (mmc1, /dev/mmcblk1):
  partition 1, ext4: rootfs.ext4

Linux root: /dev/mmcblk1p1
EOF

(
	cd "${OUTPUT_DIR}"
	sha256sum BOOT.BIN boot.scr image.ub system.dtb rootfs.ext4 \
		rootfs.tar.gz > SHA256SUMS.txt
)

echo "QSPI + eMMC release files written to:"
echo "  ${OUTPUT_DIR}"
cat "${OUTPUT_DIR}/FLASH_LAYOUT.txt"
