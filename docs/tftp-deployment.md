# TFTP deployment through U-Boot

[中文说明](tftp-deployment_zh.md)

TFTP is an optional transport into DDR. It does not add a third boot mode:
U-Boot still writes the downloaded artifacts to the existing QSPI/eMMC layout,
and the boot-mode pins still select `sdboot` or `qspiboot`.

This procedure erases QSPI and overwrites eMMC partition 1. Keep the serial
console connected, verify every address and size, and never reset or remove
power during an erase or write. If Ethernet is unavailable, use the equivalent
[JTAG deployment procedure](jtag-deployment.md).

## Prepare the TFTP server

Copy these files from the `qspi_emmc` release bundle into one readable directory
under the TFTP server root:

```text
BOOT.BIN
boot.scr
image.ub
rootfs.ext4
TFTP_LAYOUT.txt
SHA256SUMS.txt
```

Verify `SHA256SUMS.txt` on the server before deployment. On Linux, use the TFTP
root configured by the server (commonly `/srv/tftp` or `/var/lib/tftpboot`). On
Windows, bind the TFTP service to the Ethernet interface that can reach the
board and allow it through the firewall.

The board and server do not have to be connected directly, but they must be
mutually reachable. A campus DHCP lease alone does not guarantee this: client
isolation, network access control, routing policy, or UDP filtering may block
TFTP. Obtain permission from the network administrator when required.
TFTP has no authentication or encryption, so use an approved, controlled
network and verify the release checksums independently before flashing.

## Configure networking in U-Boot

Stop autoboot and first inspect the interface:

```text
Zynq> help dhcp tftpboot ping cmp mmc sf
Zynq> printenv ethaddr
Zynq> printenv ipaddr serverip netmask gatewayip
```

All six commands must be available. The repository's PetaLinux configuration
fragment enables them explicitly; rebuild U-Boot if an older image lacks one.

For DHCP, prevent U-Boot from automatically fetching a DHCP-provided boot file,
then request an address and set the TFTP server address explicitly:

```text
Zynq> setenv autoload no
Zynq> dhcp
Zynq> setenv serverip <TFTP-server-IP>
Zynq> ping ${serverip}
```

For an isolated static network, set `ipaddr`, `serverip`, and `netmask` instead.
If U-Boot reports a random MAC address, it is usable for a one-time session.
Networks that require a registered or stable MAC need a unique address assigned
by the board owner; do not copy another board's MAC address.

The examples below assume the files are in the TFTP root. Prefix each filename
if a subdirectory is used. `0x10000000` is the download address and
`0x20000000` is reserved for read-back comparison on this 1 GiB board.

## Write the eMMC root filesystem

Open the bundle's `TFTP_LAYOUT.txt` and use its generated rootfs byte size and
512-byte block count. Confirm that eMMC partition 1 still starts at block
`0x10` before writing:

```text
Zynq> mmc dev 1
Zynq> mmc part
Zynq> tftpboot 0x10000000 rootfs.ext4
```

Compare the `Bytes transferred` value and U-Boot `filesize` with the generated
`rootfs.ext4` size. Only after they match, substitute the generated block count:

```text
Zynq> mmc write 0x10000000 0x10 <rootfs-block-count>
Zynq> mmc read 0x20000000 0x10 <rootfs-block-count>
Zynq> cmp.b 0x10000000 0x20000000 ${filesize}
```

`cmp.b` must report that all bytes match. The packaging script rejects a rootfs
image that is not 512-byte aligned, so the generated block count is exact.

## Write QSPI

Probe the flash first. It must report 64 MiB on this dual-parallel board:

```text
Zynq> sf probe
```

For each file, confirm `filesize` against `TFTP_LAYOUT.txt` before the erase.
The erase lengths below are complete fixed slots from `FLASH_LAYOUT.txt`, not
the downloaded file sizes.

```text
# BOOT.BIN: offset 0x0000000, slot 0x1400000
Zynq> tftpboot 0x10000000 BOOT.BIN
Zynq> sf erase 0x0000000 0x1400000
Zynq> sf write 0x10000000 0x0000000 ${filesize}
Zynq> sf read 0x20000000 0x0000000 ${filesize}
Zynq> cmp.b 0x10000000 0x20000000 ${filesize}

# boot.scr: offset 0x1400000, slot 0x40000
Zynq> tftpboot 0x10000000 boot.scr
Zynq> sf erase 0x1400000 0x40000
Zynq> sf write 0x10000000 0x1400000 ${filesize}
Zynq> sf read 0x20000000 0x1400000 ${filesize}
Zynq> cmp.b 0x10000000 0x20000000 ${filesize}

# image.ub: offset 0x1440000, slot 0x2ac0000
Zynq> tftpboot 0x10000000 image.ub
Zynq> sf erase 0x1440000 0x2ac0000
Zynq> sf write 0x10000000 0x1440000 ${filesize}
Zynq> sf read 0x20000000 0x1440000 ${filesize}
Zynq> cmp.b 0x10000000 0x20000000 ${filesize}
```

Every comparison must succeed. Set the boot-mode pins to QSPI, reset the board,
and complete the checks in [verification.md](verification.md).

## Troubleshooting

- `Waiting for PHY auto negotiation`: check the cable, switch port, and PHY
  link LEDs.
- DHCP times out: the network may require MAC registration or reject embedded
  clients; use an approved static network or JTAG.
- `ping` works but TFTP times out: check the server root, filename case,
  interface binding, host firewall, UDP policy, and campus client isolation.
- Transfer stops on large `rootfs.ext4`: check server logs and use a TFTP server
  that supports negotiated block sizes and large files, or fall back to JTAG.
- Never proceed to `sf erase`, `sf write`, or `mmc write` after a failed or
  size-mismatched download.
