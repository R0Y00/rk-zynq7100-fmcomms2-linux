# Load one file into Zynq DDR while U-Boot is waiting at its prompt.
# Usage:
#   xsdb jtag_load_data.tcl <hw_server_url> <file> <address>

if {$argc != 3} {
    puts stderr "usage: xsdb jtag_load_data.tcl <hw_server_url> <file> <address>"
    exit 2
}

set hw_server_url [lindex $argv 0]
set input_file [file normalize [lindex $argv 1]]
set load_address [lindex $argv 2]

if {![file isfile $input_file]} {
    puts stderr "ERROR: input file does not exist: $input_file"
    exit 2
}

connect -url $hw_server_url
targets -set -nocase -filter {name =~ "arm*#0"}

if {[string first "Stopped" [state]] != 0} {
    stop
}

puts "Loading $input_file at $load_address"
dow -data $input_file $load_address
con
disconnect
puts "JTAG_DATA_LOAD_OK file=$input_file address=$load_address"
