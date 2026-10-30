# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
# New integration tooling. No simulation model is added to synthesis.
set root [file normalize [file join [file dirname [info script]] ..]]
cd $root
set project_dir [file join $root build vivado]
if {[llength [get_projects -quiet]] > 0} {
    if {[get_property NAME [current_project]] ne "RV32IM_Image_System_RGB"} {
        error "Close your current project before running this script."
    }
} elseif {[file exists [file join $project_dir RV32IM_Image_System_RGB.xpr]]} {
    open_project [file join $project_dir RV32IM_Image_System_RGB.xpr]
} else {
    create_project RV32IM_Image_System_RGB $project_dir -part xc7a100tcsg324-1
    set fp [open [file join $root scripts rtl_files.txt] r]
    set sources [split [string trim [read $fp]] "\n"]
    close $fp
    foreach f $sources {add_files -fileset sources_1 -norecurse [file join $root $f]}
    set_property file_type Verilog [get_files -of_objects [get_filesets sources_1]]
    add_files -fileset sources_1 -norecurse [file join $root contracts g18_contract.vh]
    add_files -fileset sources_1 -norecurse [file join $root rtl Santhosh cpu_defs.vh]
    set_property include_dirs [list [file join $root contracts] [file join $root rtl Santhosh]] [get_filesets sources_1]
    add_files -fileset constrs_1 -norecurse [file join $root constraints nexys_a7_100t.xdc]
    set_property top top [get_filesets sources_1]
    set_property target_language Verilog [current_project]
    set_property target_simulator XSim [current_project]
    foreach name {imem.mem dmem.mem stored_image.mem} {
        add_files -fileset sources_1 -norecurse [file join $root firmware $name]
    }
    set_property STEPS.SYNTH_DESIGN.TCL.PRE [file join $root scripts stage_memory.tcl] [get_runs synth_1]
}
update_compile_order -fileset sources_1
puts "PROJECT: [file join $project_dir RV32IM_Image_System_RGB.xpr]"
