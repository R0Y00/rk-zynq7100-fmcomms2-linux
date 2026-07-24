# 已验证的上游版本

[English](UPSTREAM_VERSIONS.md)

| 组件 | 仓库 | Commit |
| --- | --- | --- |
| ADI HDL | `https://github.com/analogdevicesinc/hdl.git` | `0ff75653c1f8c7bb6b0a04bc57f161e786f86112` |
| meta-adi | `https://github.com/analogdevicesinc/meta-adi.git` | `10578f90e0fb521279aed64c69271eb3b6448cb3` |
| ADI no-OS | `https://github.com/analogdevicesinc/no-OS.git` | `bab13f76fd68c6c69758deffa8859f1ceb5794de` |
| ADI Linux 内核 | 由 PetaLinux 安装脚本固定 | `ec1bbe510ba6764423efea7738f0feca8d0b4fb1` |

已验证工具链：

- Vivado 2025.2
- Vitis 2025.2
- PetaLinux 2025.2
- Ubuntu 22.04 LTS 构建主机

这些 commit 对应已经成功完成硬件和 Linux 验证的组合。升级上游版本应当视为
一次新的移植，并重新进行综合、时序、启动、IIO 和 USB 验证。
