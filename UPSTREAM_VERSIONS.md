# Tested upstream revisions

[中文说明](UPSTREAM_VERSIONS_zh.md)

| Component | Repository | Revision |
| --- | --- | --- |
| ADI HDL | `https://github.com/analogdevicesinc/hdl.git` | `0ff75653c1f8c7bb6b0a04bc57f161e786f86112` |
| meta-adi | `https://github.com/analogdevicesinc/meta-adi.git` | `10578f90e0fb521279aed64c69271eb3b6448cb3` |
| ADI no-OS | `https://github.com/analogdevicesinc/no-OS.git` | `bab13f76fd68c6c69758deffa8859f1ceb5794de` |
| ADI Linux kernel | selected by the PetaLinux installer | `ec1bbe510ba6764423efea7738f0feca8d0b4fb1` |

Toolchain:

- Vivado 2025.2
- Vitis 2025.2
- PetaLinux 2025.2
- Ubuntu 22.04 LTS build host

These hashes describe the successful hardware and Linux validation build.
Moving to newer upstream revisions should be treated as a new port and tested
independently.
