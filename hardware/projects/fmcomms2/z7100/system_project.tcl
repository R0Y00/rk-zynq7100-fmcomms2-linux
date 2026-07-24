###############################################################################
## Vivado 2025.2 project entry point for FMCOMMS2 + XC7Z100.
###############################################################################

set REQUIRED_VIVADO_VERSION "2025.2"
source ../../../scripts/adi_env.tcl
source $ad_hdl_dir/projects/scripts/adi_project_xilinx.tcl
source $ad_hdl_dir/projects/scripts/adi_board.tcl

set ADI_POST_ROUTE_SCRIPT [file normalize $ad_hdl_dir/projects/scripts/auto_timing_fix_xilinx.tcl]
set PROJECT_NAME fmcomms2_z7100

adi_project_create $PROJECT_NAME 0 {} xc7z100ffg900-2
adi_project_files $PROJECT_NAME [list \
  "system_top.v" \
  "system_constr.xdc" \
  "$ad_hdl_dir/library/common/ad_iobuf.v" ]

set_property strategy Congestion_SpreadLogic_high [get_runs impl_1]

adi_project_run $PROJECT_NAME
if {![info exists ::env(ADI_SKIP_SYNTHESIS)]} {
  source $ad_hdl_dir/library/axi_ad9361/axi_ad9361_delay.tcl
}
