# Create/open the integrated project and reconcile all required sources.
# File-taking Vivado commands expect Tcl lists: a quoted string alone is not
# enough when a directory (for example "Santhosh Gudipati") contains a space.
set root [file normalize [file join [file dirname [info script]] ..]]
cd $root

namespace eval g18_project {
    proc add_missing {fileset paths} {
        set existing [get_files -quiet -of_objects [get_filesets $fileset]]
        set missing {}
        foreach path $paths {
            if {[lsearch -exact $existing $path] < 0} {
                lappend missing $path
            }
        }
        if {[llength $missing] > 0} {
            add_files -fileset $fileset -norecurse $missing
        }
    }
}

# Construct real Tcl lists; each absolute filename remains one list element.
set fp [open [file join $root scripts rtl_files.txt] r]
set entries [split [read $fp] "\n"]
close $fp
set rtl_sources {}
foreach entry $entries {
    set entry [string trim $entry]
    if {$entry ne ""} {
        lappend rtl_sources [file normalize [file join $root $entry]]
    }
}
set header_sources [list \
    [file join $root contracts g18_contract.vh] \
    [file join $root rtl Santhosh cpu_defs.vh]]
set memory_sources {}
foreach name {imem.mem dmem.mem stored_image.mem} {
    lappend memory_sources [file join $root firmware $name]
}
set constraint_sources [list [file join $root constraints nexys_a7_100t.xdc]]
foreach path [concat $rtl_sources $header_sources $memory_sources $constraint_sources] {
    if {![file exists $path]} {error "Required project source is missing: $path"}
}

# Relative project paths also avoid passing a space-containing project pathname
# through the Vivado command parser. The working directory is already $root.
set project_dir [file join build vivado]
set project_file [file join $project_dir RV32IM_Image_System.xpr]
if {[llength [get_projects -quiet]] > 0} {
    if {[get_property NAME [current_project]] ne "RV32IM_Image_System"} {
        error "Close your current project before running this script."
    }
    if {[file normalize [get_property DIRECTORY [current_project]]] ne [file normalize $project_dir]} {
        error "Close the RV32IM project from the other directory before running this script."
    }
} elseif {[file exists $project_file]} {
    open_project $project_file
} else {
    create_project RV32IM_Image_System $project_dir -part xc7a100tcsg324-1
}

# Reconcile even after a previous source operation failed partway through.
g18_project::add_missing sources_1 $rtl_sources
set_property file_type Verilog [get_files -of_objects [get_filesets sources_1] $rtl_sources]
g18_project::add_missing sources_1 $header_sources
g18_project::add_missing sources_1 $memory_sources
g18_project::add_missing constrs_1 $constraint_sources
set_property include_dirs [list [file join $root contracts] [file join $root rtl Santhosh]] [get_filesets sources_1]
set_property top top [get_filesets sources_1]
set_property target_language Verilog [current_project]
set_property target_simulator XSim [current_project]
set_property STEPS.SYNTH_DESIGN.TCL.PRE [file join $root scripts stage_memory.tcl] [get_runs synth_1]
update_compile_order -fileset sources_1
puts "PROJECT: [file normalize $project_file]"
