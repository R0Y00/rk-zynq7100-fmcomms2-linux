# PetaLinux 2025.2 构建

[English](petalinux-build.md)

## 主机要求

- Ubuntu 22.04 LTS
- PetaLinux 2025.2
- RK-ZYNQ7100/FMCOMMS2 Vivado 2025.2 XSA
- 第一次下载 Yocto 和 meta-adi 源码时需要互联网连接

## 创建工程并导入硬件

```bash
source "$HOME/amd/petalinux/2025.2/settings.sh"
mkdir -p "$HOME/work/z7100_linux"
cd "$HOME/work/z7100_linux"
petalinux-create project -n z7100_fmcomms2 --template zynq
cd z7100_fmcomms2
petalinux-config --get-hw-description /path/to/system.xsa
```

安装本仓库的移植层：

```bash
bash /path/to/repo/petalinux/install_into_project.sh "$PWD"
```

安装脚本会把固定版本的 `meta-adi` 放到
`$HOME/work/layers/meta-adi`，并安装设备树、内核配置、Avahi 服务和 USB
复合设备配方。

## 构建和打包

```bash
petalinux-build -c device-tree
petalinux-build
bash /path/to/repo/petalinux/package_sd_boot.sh "$PWD"
```

把 `out/sd_boot` 中的 `BOOT.BIN`、`boot.scr` 和 `image.ub` 复制到 FAT
启动分区。`system.dtb` 和 SHA-256 校验值用于检查，不要求由 BootROM 直接
加载。

## 首次构建修复

如果固定版本的 ADI 内核启用了无关的 ADRV9001/ADRV9025 源码，或者首次构建
出现旧配方状态，可以执行：

```bash
bash /path/to/repo/petalinux/repair_after_first_build.sh "$PWD"
petalinux-build
```

不要对其他无关的 PetaLinux 工程运行该修复脚本。
