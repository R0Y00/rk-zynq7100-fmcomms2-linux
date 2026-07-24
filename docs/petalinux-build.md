# PetaLinux 2025.2 build

[中文说明](petalinux-build_zh.md)

## Host requirements

- Ubuntu 22.04 LTS
- PetaLinux 2025.2
- a Vivado 2025.2 XSA for the XC7Z100/FMCOMMS2 design
- Internet access for the first Yocto/meta-adi source download

## Create and import hardware

```bash
source "$HOME/amd/petalinux/2025.2/settings.sh"
mkdir -p "$HOME/work/z7100_linux"
cd "$HOME/work/z7100_linux"
petalinux-create project -n z7100_fmcomms2 --template zynq
cd z7100_fmcomms2
petalinux-config --get-hw-description /path/to/system.xsa
```

Install this port:

```bash
bash /path/to/repo/petalinux/install_into_project.sh "$PWD"
```

The installer obtains the pinned `meta-adi` revision at
`$HOME/work/layers/meta-adi`, installs the machine device tree, kernel fragment,
Avahi service and composite USB gadget recipe.

## Build and package

```bash
petalinux-build -c device-tree
petalinux-build
bash /path/to/repo/petalinux/package_sd_boot.sh "$PWD"
```

Copy `BOOT.BIN`, `boot.scr` and `image.ub` from `out/sd_boot` to a FAT
partition. The generated `system.dtb` copy and SHA-256 sums are provided for
inspection.

## Known first-build repair

If the pinned ADI kernel enables unrelated ADRV9001/ADRV9025 sources or the
first build exposes stale recipe state, run:

```bash
bash /path/to/repo/petalinux/repair_after_first_build.sh "$PWD"
petalinux-build
```

Do not run this repair against an unrelated PetaLinux project.
