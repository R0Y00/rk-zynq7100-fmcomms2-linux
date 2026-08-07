# RK-ZYNQ7100 volatile JTAG Linux smoke test
# Addresses are the PetaLinux 2025.2 Zynq JTAG download addresses:
#   DTB     0x00100000
#   uImage  0x00200000
#   ramdisk 0x04000000

setenv bootargs 'console=ttyPS0,115200 earlycon root=/dev/ram0 rw'
bootm 0x00200000 0x04000000 0x00100000
