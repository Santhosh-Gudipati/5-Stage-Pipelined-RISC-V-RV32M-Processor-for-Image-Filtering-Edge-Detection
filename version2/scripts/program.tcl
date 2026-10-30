# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
set root [file normalize [file join [file dirname [info script]] ..]]
set bit_file [file join $root build vivado RV32IM_Image_System_RGB.runs impl_1 top.bit]
if {![file exists $bit_file]} {error "First run scripts/build_fpga.tcl successfully"}
open_hw_manager
if {[llength [get_hw_servers -quiet]] == 0} {connect_hw_server}
if {[llength [get_hw_devices -quiet]] == 0} {open_hw_target}
set devices [get_hw_devices -quiet -filter {PART =~ xc7a100t*}]
if {[llength $devices] != 1} {error "Expected one connected xc7a100t"}
set device [lindex $devices 0]
current_hw_device $device
set_property PROGRAM.FILE $bit_file $device
set_property PROBES.FILE {} $device
set_property FULL_PROBES.FILE {} $device
program_hw_devices $device
puts "Programmed. Wait for firmware-ready LD2; then use the laptop utility."
