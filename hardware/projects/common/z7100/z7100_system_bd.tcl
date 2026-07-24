###############################################################################
## RK-ZYNQ7100 carrier base design for the local FMCOMMS2 port.
## The PS7 board-specific settings are imported from ../../../../ps_reference.tcl.
###############################################################################

set CACHE_COHERENCY false

create_bd_intf_port -mode Master -vlnv xilinx.com:interface:ddrx_rtl:1.0 ddr
create_bd_intf_port -mode Master -vlnv xilinx.com:display_processing_system7:fixedio_rtl:1.0 fixed_io

create_bd_port -dir O spi0_csn_2_o
create_bd_port -dir O spi0_csn_1_o
create_bd_port -dir O spi0_csn_0_o
create_bd_port -dir I spi0_csn_i
create_bd_port -dir I spi0_clk_i
create_bd_port -dir O spi0_clk_o
create_bd_port -dir I spi0_sdo_i
create_bd_port -dir O spi0_sdo_o
create_bd_port -dir I spi0_sdi_i

create_bd_port -dir I -from 63 -to 0 gpio_i
create_bd_port -dir O -from 63 -to 0 gpio_o
create_bd_port -dir O -from 63 -to 0 gpio_t

proc z7100_apply_ps_reference_config {cell_name} {
  global ad_hdl_dir

  set reference_tcl [file normalize "$ad_hdl_dir/../ps_reference.tcl"]
  if {![file exists $reference_tcl]} {
    error "Missing PS configuration export: $reference_tcl"
  }

  set fp [open $reference_tcl r]
  set contents [read $fp]
  close $fp

  set cell_marker "create_bd_cell -type ip -vlnv xilinx.com:ip:processing_system7:5.5 processing_system7_0"
  set cell_pos [string first $cell_marker $contents]
  set command_marker "set_property -dict \[list \\\n"
  set command_start [string first $command_marker $contents $cell_pos]
  set command_end_marker "] \$processing_system7_0"
  set command_end [string first $command_end_marker $contents $command_start]

  if {$cell_pos < 0 || $command_start < 0 || $command_end < 0} {
    error "Could not extract the PS7 property block from $reference_tcl"
  }

  set command_end [expr {$command_end + [string length $command_end_marker] - 1}]
  set property_command [string range $contents $command_start $command_end]
  set property_command [string map [list {$processing_system7_0} "\[get_bd_cells $cell_name\]"] $property_command]
  uplevel #0 $property_command
}

ad_ip_instance processing_system7 sys_ps7
z7100_apply_ps_reference_config sys_ps7

# Required by the ADI CPU register interconnect and the two clock/reset domains.
ad_ip_parameter sys_ps7 CONFIG.PCW_USE_M_AXI_GP0 1
ad_ip_parameter sys_ps7 CONFIG.PCW_EN_RST1_PORT 1
ad_ip_parameter sys_ps7 CONFIG.PCW_IRQ_F2P_MODE REVERSE

ad_ip_instance ilconcat sys_concat_intc
ad_ip_parameter sys_concat_intc CONFIG.NUM_PORTS 16

ad_ip_instance proc_sys_reset sys_rstgen
ad_ip_parameter sys_rstgen CONFIG.C_EXT_RST_WIDTH 1
ad_ip_instance proc_sys_reset sys_200m_rstgen
ad_ip_parameter sys_200m_rstgen CONFIG.C_EXT_RST_WIDTH 1

ad_connect sys_cpu_clk sys_ps7/FCLK_CLK0
ad_connect sys_200m_clk sys_ps7/FCLK_CLK1
ad_connect sys_cpu_reset sys_rstgen/peripheral_reset
ad_connect sys_cpu_resetn sys_rstgen/peripheral_aresetn
ad_connect sys_cpu_clk sys_rstgen/slowest_sync_clk
ad_connect sys_rstgen/ext_reset_in sys_ps7/FCLK_RESET0_N
ad_connect sys_200m_reset sys_200m_rstgen/peripheral_reset
ad_connect sys_200m_resetn sys_200m_rstgen/peripheral_aresetn
ad_connect sys_200m_clk sys_200m_rstgen/slowest_sync_clk
ad_connect sys_200m_rstgen/ext_reset_in sys_ps7/FCLK_RESET1_N

set sys_cpu_clk       [get_bd_nets sys_cpu_clk]
set sys_dma_clk       [get_bd_nets sys_200m_clk]
set sys_iodelay_clk   [get_bd_nets sys_200m_clk]
set sys_cpu_reset     [get_bd_nets sys_cpu_reset]
set sys_cpu_resetn    [get_bd_nets sys_cpu_resetn]
set sys_dma_reset     [get_bd_nets sys_200m_reset]
set sys_dma_resetn    [get_bd_nets sys_200m_resetn]
set sys_iodelay_reset [get_bd_nets sys_200m_reset]
set sys_iodelay_resetn [get_bd_nets sys_200m_resetn]

ad_connect ddr sys_ps7/DDR
ad_connect fixed_io sys_ps7/FIXED_IO
ad_connect gpio_i sys_ps7/GPIO_I
ad_connect gpio_o sys_ps7/GPIO_O
ad_connect gpio_t sys_ps7/GPIO_T

ad_connect spi0_csn_2_o sys_ps7/SPI0_SS2_O
ad_connect spi0_csn_1_o sys_ps7/SPI0_SS1_O
ad_connect spi0_csn_0_o sys_ps7/SPI0_SS_O
ad_connect spi0_csn_i sys_ps7/SPI0_SS_I
ad_connect spi0_clk_i sys_ps7/SPI0_SCLK_I
ad_connect spi0_clk_o sys_ps7/SPI0_SCLK_O
ad_connect spi0_sdo_i sys_ps7/SPI0_MOSI_I
ad_connect spi0_sdo_o sys_ps7/SPI0_MOSI_O
ad_connect spi0_sdi_i sys_ps7/SPI0_MISO_I

ad_ip_instance axi_sysid axi_sysid_0
ad_ip_instance sysid_rom rom_sys_0
ad_connect axi_sysid_0/rom_addr rom_sys_0/rom_addr
ad_connect axi_sysid_0/sys_rom_data rom_sys_0/rom_data
ad_connect sys_cpu_clk rom_sys_0/clk

ad_connect sys_concat_intc/dout sys_ps7/IRQ_F2P
for {set i 0} {$i < 16} {incr i} {
  ad_connect sys_concat_intc/In${i} GND
}

ad_cpu_interconnect 0x45000000 axi_sysid_0
