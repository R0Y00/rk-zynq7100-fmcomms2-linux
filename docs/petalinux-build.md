# PetaLinux 2025.2 build

[中文说明](petalinux-build_zh.md)

## Host requirements

- Ubuntu 22.04 LTS
- PetaLinux 2025.2
- A Vivado 2025.2 XSA for the XC7Z100/FMCOMMS2 design
- Internet access for the first Yocto/meta-adi source download

## Create and import hardware

```bash
source "$HOME/petalinux/2025.2/settings.sh"
mkdir -p "$HOME/work/z7100_linux"
cd "$HOME/work/z7100_linux"
petalinux-create project -n z7100_fmcomms2 --template zynq
cd z7100_fmcomms2
petalinux-config --get-hw-description /path/to/system.xsa
bash /path/to/repo/petalinux/install_into_project.sh "$PWD"
```

The installer obtains the pinned `meta-adi` revision, installs the device tree,
kernel fragment, Avahi service and composite USB gadget recipe, and selects the
single universal EXT4 boot configuration.

## Build and package

```bash
petalinux-build
bash /path/to/repo/petalinux/package_all_boot.sh "$PWD"
```

This one build is packaged into `out/sd_boot` and `out/qspi_emmc`. The former
contains files for an SD FAT boot partition plus `rootfs.ext4`; the latter
contains the same artifacts together with a checked `FLASH_LAYOUT.txt` for
QSPI/eMMC deployment. See [emmc-rootfs.md](emmc-rootfs.md).

## Known first-build repair

If the pinned ADI kernel enables unrelated ADRV9001/ADRV9025 sources or the
first build exposes stale recipe state, run:

```bash
bash /path/to/repo/petalinux/repair_after_first_build.sh "$PWD"
petalinux-build
bash /path/to/repo/petalinux/package_all_boot.sh "$PWD"
```

Do not run this repair against an unrelated PetaLinux project.
