# PetaLinux 2025.2 构建

[English](petalinux-build.md)

## 主机要求

- Ubuntu 22.04 LTS
- PetaLinux 2025.2
- RK-ZYNQ7100/FMCOMMS2 的 Vivado 2025.2 XSA
- 第一次下载 Yocto 和 meta-adi 源码时需要互联网连接

## 创建工程并导入硬件

```bash
source "$HOME/petalinux/2025.2/settings.sh"
mkdir -p "$HOME/work/z7100_linux"
cd "$HOME/work/z7100_linux"
petalinux-create project -n z7100_fmcomms2 --template zynq
cd z7100_fmcomms2
petalinux-config --get-hw-description /path/to/system.xsa
bash /path/to/repo/petalinux/install_into_project.sh "$PWD"
```

安装脚本会获取固定版本的 `meta-adi`，安装设备树、内核配置、Avahi 服务和 USB
复合设备配方，并设置唯一的通用 EXT4 启动配置。

## 构建和打包

```bash
petalinux-build
bash /path/to/repo/petalinux/package_all_boot.sh "$PWD"
```

同一次构建会打包到 `out/sd_boot` 和 `out/qspi_emmc`。前者提供 SD FAT 启动
分区所需文件及 `rootfs.ext4`；后者提供相同产物和经过边界检查的
`FLASH_LAYOUT.txt`，用于 QSPI/eMMC 部署。详见
[emmc-rootfs_zh.md](emmc-rootfs_zh.md)。

## 首次构建修复

如果固定版本的 ADI 内核启用了无关的 ADRV9001/ADRV9025 源码，或首次构建出现
旧配方状态，可以执行：

```bash
bash /path/to/repo/petalinux/repair_after_first_build.sh "$PWD"
petalinux-build
bash /path/to/repo/petalinux/package_all_boot.sh "$PWD"
```

不要对其他无关的 PetaLinux 工程运行该修复脚本。
