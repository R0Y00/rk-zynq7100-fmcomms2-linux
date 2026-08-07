# 通过 U-Boot 使用 TFTP 部署

[English](tftp-deployment.md)

TFTP 只是把文件送入 DDR 的可选传输方式，并不是第三种启动模式。U-Boot 仍把下载的
文件写入现有 QSPI/eMMC 布局，启动拨码仍只选择 `sdboot` 或 `qspiboot`。

本流程会擦除 QSPI，并覆盖 eMMC 第一分区。操作时应保持串口连接，逐项核对地址和
长度；擦除或写入期间严禁复位、断电。无法使用以太网时，可改用等价的
[JTAG 部署流程](jtag-deployment_zh.md)。

## 准备 TFTP 服务器

从 `qspi_emmc` 发布包中把以下文件放入 TFTP 服务器根目录下的同一个可读目录：

```text
BOOT.BIN
boot.scr
image.ub
rootfs.ext4
TFTP_LAYOUT.txt
SHA256SUMS.txt
```

部署前在服务器上使用 `SHA256SUMS.txt` 校验文件。Linux 应以服务器实际配置的 TFTP
根目录为准，常见路径是 `/srv/tftp` 或 `/var/lib/tftpboot`。Windows 上应让 TFTP
服务绑定到能够访问开发板的以太网接口，并在防火墙中放行该服务。

开发板与服务器不必直连，但必须能够互相访问。仅仅都获得校园网 DHCP 地址并不能保证
TFTP 可用：客户端隔离、准入认证、路由策略或 UDP 过滤都可能阻断传输；需要时应先取得
网络管理员许可。
TFTP 不提供认证和加密，因此只能在获准、可控的网络中使用，并应在烧写前通过独立渠道
核对发布文件的校验值。

## 在 U-Boot 中配置网络

中止自动启动，先查看网卡配置：

```text
Zynq> help dhcp tftpboot ping cmp mmc sf
Zynq> printenv ethaddr
Zynq> printenv ipaddr serverip netmask gatewayip
```

这六条命令必须全部存在。本仓库的 PetaLinux 配置片段会显式启用它们；若旧镜像缺少
其中任何一条，应重新构建 U-Boot。

使用 DHCP 时，先禁止 U-Boot 自动下载 DHCP 下发的启动文件，再获取地址并明确设置
TFTP 服务器地址：

```text
Zynq> setenv autoload no
Zynq> dhcp
Zynq> setenv serverip <TFTP服务器IP>
Zynq> ping ${serverip}
```

使用隔离的静态网络时，改为设置 `ipaddr`、`serverip` 和 `netmask`。如果 U-Boot
提示使用随机 MAC，它可以用于一次性会话；若校园网要求登记或固定 MAC，应由板卡所有者
为每块板分配唯一地址，不能照抄其他板卡的 MAC。

以下示例假设文件位于 TFTP 根目录；如果放在子目录，需要给文件名加上目录前缀。
本板 1 GiB DDR 中，`0x10000000` 用作下载地址，`0x20000000` 留作读回比较地址。

## 写入 eMMC 根文件系统

打开发布包中的 `TFTP_LAYOUT.txt`，使用其中自动生成的 rootfs 字节数和 512 字节块数。
写入前必须确认 eMMC 第一分区仍从 `0x10` 块开始：

```text
Zynq> mmc dev 1
Zynq> mmc part
Zynq> tftpboot 0x10000000 rootfs.ext4
```

将 `Bytes transferred` 和 U-Boot 的 `filesize` 与文件中生成的 `rootfs.ext4` 长度
比较。完全一致后，才把生成的块数代入以下命令：

```text
Zynq> mmc write 0x10000000 0x10 <rootfs块数>
Zynq> mmc read 0x20000000 0x10 <rootfs块数>
Zynq> cmp.b 0x10000000 0x20000000 ${filesize}
```

`cmp.b` 必须报告全部字节相同。打包脚本会拒绝未按 512 字节对齐的 rootfs，因此生成的
写入块数是精确值。

## 写入 QSPI

首先探测 QSPI；本板双并联器件必须报告 64 MiB：

```text
Zynq> sf probe
```

每个文件都必须在擦除前将 `filesize` 与 `TFTP_LAYOUT.txt` 核对。下列擦除长度来自
`FLASH_LAYOUT.txt` 中的完整固定槽位，不是文件下载长度。

```text
# BOOT.BIN：偏移 0x0000000，槽位 0x1400000
Zynq> tftpboot 0x10000000 BOOT.BIN
Zynq> sf erase 0x0000000 0x1400000
Zynq> sf write 0x10000000 0x0000000 ${filesize}
Zynq> sf read 0x20000000 0x0000000 ${filesize}
Zynq> cmp.b 0x10000000 0x20000000 ${filesize}

# boot.scr：偏移 0x1400000，槽位 0x40000
Zynq> tftpboot 0x10000000 boot.scr
Zynq> sf erase 0x1400000 0x40000
Zynq> sf write 0x10000000 0x1400000 ${filesize}
Zynq> sf read 0x20000000 0x1400000 ${filesize}
Zynq> cmp.b 0x10000000 0x20000000 ${filesize}

# image.ub：偏移 0x1440000，槽位 0x2ac0000
Zynq> tftpboot 0x10000000 image.ub
Zynq> sf erase 0x1440000 0x2ac0000
Zynq> sf write 0x10000000 0x1440000 ${filesize}
Zynq> sf read 0x20000000 0x1440000 ${filesize}
Zynq> cmp.b 0x10000000 0x20000000 ${filesize}
```

三次读回比较都必须成功。然后把启动拨码设为 QSPI，复位并完成
[上板验证](verification_zh.md)。

## 常见问题

- 停在 `Waiting for PHY auto negotiation`：检查网线、交换机端口和 PHY 链路灯。
- DHCP 超时：网络可能要求登记 MAC 或拒绝嵌入式终端；改用获准的静态网络或 JTAG。
- `ping` 正常但 TFTP 超时：检查服务器根目录、文件名大小写、监听接口、主机防火墙、
  UDP 策略和校园网客户端隔离。
- 大容量 `rootfs.ext4` 中途停止：查看服务器日志，换用支持协商块长度和大文件的 TFTP
  服务器，或者改用 JTAG。
- 下载失败或长度不一致时，绝不能继续执行 `sf erase`、`sf write` 或 `mmc write`。
