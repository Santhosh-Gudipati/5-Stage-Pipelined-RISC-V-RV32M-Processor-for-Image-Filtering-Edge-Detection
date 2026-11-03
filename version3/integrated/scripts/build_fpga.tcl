# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
# Run only after regression success. This script checks actual routed timing.
# Source by a simple relative filename after changing to the project root.
# Vivado's source wrapper can parse an absolute pathname containing spaces as
# multiple positional options. Tcl's cd accepts the complete pathname here.
set root [file normalize [file join [file dirname [info script]] ..]]
cd $root
source ./scripts/project.tcl
file mkdir [file join $root reports vivado]
# Stage relative readmemh paths in the actual synthesis working directory.
# Vivado does not reliably permit overrides of string parameters via -generic.
set synth_dir [get_property DIRECTORY [get_runs synth_1]]
file mkdir [file join $synth_dir firmware]
foreach name {imem.mem dmem.mem stored_image.mem} {
    if {![file exists [file join $root firmware $name]]} {error "Missing firmware/$name"}
    file copy -force [file join $root firmware $name] [file join $synth_dir firmware $name]
}
launch_runs synth_1 -jobs 2
wait_on_run synth_1
if {![string match "*Complete*" [get_property STATUS [get_runs synth_1]]]} {error "Synthesis failed"}
open_run synth_1
report_utilization -hierarchical -file [file join $root reports vivado synthesis_utilization.rpt]
report_clock_interaction -file [file join $root reports vivado clock_interaction.rpt]
close_design
launch_runs impl_1 -to_step route_design -jobs 2
wait_on_run impl_1
if {![string match "*Complete*" [get_property STATUS [get_runs impl_1]]]} {error "Implementation failed"}
open_run impl_1
report_timing_summary -report_unconstrained -file [file join $root reports vivado routed_timing.rpt]
report_utilization -hierarchical -file [file join $root reports vivado routed_utilization.rpt]
report_drc -file [file join $root reports vivado drc.rpt]
report_clock_networks -file [file join $root reports vivado clock_networks.rpt]
report_cdc -file [file join $root reports vivado cdc.rpt]
check_timing -verbose -file [file join $root reports vivado check_timing.rpt]
report_pulse_width -all_violators -file [file join $root reports vivado pulse_width.rpt]
foreach type {max min} {
    set paths [get_timing_paths -delay_type $type -max_paths 1]
    if {[llength $paths] == 0} {error "No $type timing paths; inspect clocks and constraints"}
    if {[get_property SLACK [lindex $paths 0]] < 0} {error "Routed $type timing violation; bitstream stopped"}
}
set fp [open [file join $root reports vivado routed_timing.rpt] r]
set timing_text [read $fp]
close $fp
if {![string match "*All user specified timing constraints are met*" $timing_text]} {
    error "Timing report does not confirm all specified timing checks. Inspect report."
}
foreach check_name {no_clock unconstrained_internal_endpoints loops latch_loops} {
    set expression [format {checking %s \(([1-9][0-9]*)\)} $check_name]
    if {[regexp $expression $timing_text]} {
        error "Unconstrained/invalid functional timing category $check_name. Inspect report."
    }
}
set errors [get_drc_violations -quiet -filter {SEVERITY == Error}]
if {[llength $errors] > 0} {error "DRC errors; inspect reports/vivado/drc.rpt"}
close_design
launch_runs impl_1 -to_step write_bitstream -jobs 2
wait_on_run impl_1
set bit_file [file join [get_property DIRECTORY [get_runs impl_1]] top.bit]
if {![file exists $bit_file]} {error "Bitstream was not generated"}
puts "BITSTREAM READY: $bit_file"
puts "Review CDC/check_timing reports and confirm no unconstrained functional path before programming."
