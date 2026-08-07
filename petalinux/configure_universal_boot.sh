#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="${1:-$PWD}"

fail() {
	echo "ERROR: $*" >&2
	exit 1
}

[[ -n "${PETALINUX:-}" ]] || fail "source the PetaLinux settings.sh first"
[[ -f "${PROJECT_ROOT}/project-spec/configs/config" ]] ||
	fail "not a PetaLinux project: ${PROJECT_ROOT}"

PROJECT_ROOT="$(cd "${PROJECT_ROOT}" && pwd)"
CONFIG_FILE="${PROJECT_ROOT}/project-spec/configs/config"
UBOOT_CFG="${PROJECT_ROOT}/project-spec/meta-user/recipes-bsp/u-boot/files/bsp.cfg"

set_cfg() {
	local key="$1"
	local value="$2"
	sed -i -e "/^${key}=/d" -e "/^# ${key} is not set$/d" "${CONFIG_FILE}"
	printf '%s=%s\n' "${key}" "${value}" >> "${CONFIG_FILE}"
}

unset_cfg() {
	local key="$1"
	sed -i -e "/^${key}=/d" -e "/^# ${key} is not set$/d" "${CONFIG_FILE}"
	printf '# %s is not set\n' "${key}" >> "${CONFIG_FILE}"
}

set_uboot_cfg() {
	local key="$1"
	local value="$2"
	sed -i -e "/^${key}=/d" -e "/^# ${key} is not set$/d" "${UBOOT_CFG}"
	printf '%s=%s\n' "${key}" "${value}" >> "${UBOOT_CFG}"
}

# One persistent EXT4 build is used for both boot sources.  The universal boot
# script follows U-Boot's modeboot value: sdboot uses SD0, while qspiboot uses
# QSPI plus eMMC partition 1.  Do not embed initramfs in image.ub; it would also
# exceed the QSPI layout.
unset_cfg CONFIG_SUBSYSTEM_ROOTFS_INITRAMFS
unset_cfg CONFIG_SUBSYSTEM_ROOTFS_INITRD
unset_cfg CONFIG_SUBSYSTEM_ROOTFS_UBIFS
unset_cfg CONFIG_SUBSYSTEM_ROOTFS_NFS
set_cfg CONFIG_SUBSYSTEM_ROOTFS_EXT4 y
unset_cfg CONFIG_SUBSYSTEM_ROOTFS_OTHER
unset_cfg CONFIG_SUBSYSTEM_BOOTARGS_AUTO
unset_cfg CONFIG_SUBSYSTEM_BOOTARGS_EARLYPRINTK
unset_cfg CONFIG_SUBSYSTEM_EXTRA_BOOTARGS
set_cfg CONFIG_SUBSYSTEM_USER_CMDLINE '"console=ttyPS0,115200 earlycon rootwait rw"'

# Common 64-MiB dual-parallel QSPI layout. BOOT.BIN is about 18 MiB because it
# includes the XC7Z100 bitstream; the stock PetaLinux offsets overlap it.
set_cfg CONFIG_SUBSYSTEM_FLASH_PS7_QSPI_0_PART0_NAME '"qspi-boot"'
set_cfg CONFIG_SUBSYSTEM_FLASH_PS7_QSPI_0_PART0_SIZE 0x1400000
set_cfg CONFIG_SUBSYSTEM_FLASH_PS7_QSPI_0_PART1_NAME '"qspi-bootscr"'
set_cfg CONFIG_SUBSYSTEM_FLASH_PS7_QSPI_0_PART1_SIZE 0x40000
set_cfg CONFIG_SUBSYSTEM_FLASH_PS7_QSPI_0_PART2_NAME '"qspi-fit"'
set_cfg CONFIG_SUBSYSTEM_FLASH_PS7_QSPI_0_PART2_SIZE 0x2AC0000
set_cfg CONFIG_SUBSYSTEM_UBOOT_QSPI_FIT_IMAGE_OFFSET 0x1440000
set_cfg CONFIG_SUBSYSTEM_UBOOT_QSPI_FIT_IMAGE_SIZE 0x2AC0000

mkdir -p "$(dirname "${UBOOT_CFG}")"
touch "${UBOOT_CFG}"
set_uboot_cfg CONFIG_BOOT_SCRIPT_OFFSET 0x1400000

# Keep the commands required by both guarded deployment transports explicit.
# CONFIG_CMD_MEMORY provides cmp.b in U-Boot 2025.01. Disabling DHCP autoload
# prevents a campus DHCP server from supplying and executing an unrelated boot
# filename before the operator explicitly requests a release artifact.
set_uboot_cfg CONFIG_CMD_NET y
set_uboot_cfg CONFIG_CMD_DHCP y
set_uboot_cfg CONFIG_CMD_TFTPBOOT y
set_uboot_cfg CONFIG_CMD_PING y
set_uboot_cfg CONFIG_SYS_DISABLE_AUTOLOAD y
set_uboot_cfg CONFIG_CMD_MEMORY y
set_uboot_cfg CONFIG_CMD_MMC y
set_uboot_cfg CONFIG_CMD_SF y

rm -f "${PROJECT_ROOT}/project-spec/configs/z7100-boot-profile"

cd "${PROJECT_ROOT}"
petalinux-config --silentconfig

grep -q '^CONFIG_SUBSYSTEM_ROOTFS_EXT4=y$' "${CONFIG_FILE}" ||
	fail "PetaLinux did not retain the EXT4 rootfs selection"
grep -q '^CONFIG_SUBSYSTEM_USER_CMDLINE="console=ttyPS0,115200 earlycon rootwait rw"$' "${CONFIG_FILE}" ||
	fail "PetaLinux did not retain the universal kernel command line"

echo "Configured one-build SD/QSPI boot support."
echo "  SD rootfs:   /dev/mmcblk0p2 when SD partition 2 is ext4"
echo "  QSPI rootfs: /dev/mmcblk1p1 on eMMC"
echo "  Deployment:  explicit U-Boot JTAG and DHCP/TFTP commands enabled"
