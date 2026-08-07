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
ROOTFS_SIZE="$(stat -c '%s' "${COMMON_BUNDLE}/rootfs.ext4")"
(( ROOTFS_SIZE % 512 == 0 )) || fail "rootfs.ext4 size is not 512-byte aligned"
ROOTFS_BLOCKS="$((ROOTFS_SIZE / 512))"
printf -v BOOT_SIZE_HEX '0x%x' "${BOOT_SIZE}"
printf -v SCRIPT_SIZE_HEX '0x%x' "${SCRIPT_SIZE}"
printf -v FIT_SIZE_HEX '0x%x' "${FIT_SIZE}"
printf -v ROOTFS_SIZE_HEX '0x%x' "${ROOTFS_SIZE}"
printf -v ROOTFS_BLOCKS_HEX '0x%x' "${ROOTFS_BLOCKS}"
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

cat > "${OUTPUT_DIR}/TFTP_LAYOUT.txt" <<EOF
RK-ZYNQ7100 TFTP-to-DDR deployment values

DDR download address: 0x10000000
DDR read-back address: 0x20000000

Artifact       bytes       hex bytes     destination
BOOT.BIN       ${BOOT_SIZE}  ${BOOT_SIZE_HEX}  QSPI offset 0x0000000
boot.scr       ${SCRIPT_SIZE}  ${SCRIPT_SIZE_HEX}  QSPI offset 0x1400000
image.ub       ${FIT_SIZE}  ${FIT_SIZE_HEX}  QSPI offset 0x1440000
rootfs.ext4    ${ROOTFS_SIZE}  ${ROOTFS_SIZE_HEX}  eMMC mmc1 partition 1

rootfs.ext4 eMMC write count: ${ROOTFS_BLOCKS} blocks (${ROOTFS_BLOCKS_HEX})
rootfs.ext4 eMMC start block: 16 (0x10)

These values are generated from this exact bundle. Before every sf/mmc write,
confirm that U-Boot's downloaded filesize matches the corresponding hex value.
See docs/tftp-deployment.md or docs/tftp-deployment_zh.md for the guarded
download, erase, write and read-back procedure.
EOF

(
	cd "${OUTPUT_DIR}"
	sha256sum BOOT.BIN boot.scr image.ub system.dtb rootfs.ext4 \
		rootfs.tar.gz FLASH_LAYOUT.txt TFTP_LAYOUT.txt > SHA256SUMS.txt
)

echo "QSPI + eMMC release files written to:"
echo "  ${OUTPUT_DIR}"
cat "${OUTPUT_DIR}/FLASH_LAYOUT.txt"
