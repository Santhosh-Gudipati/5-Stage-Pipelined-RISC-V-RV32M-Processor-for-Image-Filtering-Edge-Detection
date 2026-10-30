# Windows launcher fix: pass simulation options through an XSim response file.
# Uses the existing RTL, benches and goldens without modifying them.
# Put this file in RV32IM_Image_System_RGB/scripts/ and source it from Vivado.
# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
# Usage in Vivado Tcl Console: source C:/FPGA/RV32IM_Image_System_RGB/scripts/run_xsim.tcl
# Optional: set selected_tests {fabric system}; then source this file.
set root [file normalize [file join [file dirname [info script]] ..]]
cd $root
file mkdir reports/xsim
file mkdir reports/executed
# Validate every expected file before a simulator can accept unknown/zero data.
set fp [open scripts/memory_files.tsv r]
set memory_specs [split [string trim [read $fp]] "\n"]
close $fp
foreach specification $memory_specs {
    lassign [split $specification "\t"] filename count
    if {![file exists $filename]} {error "Missing memory/golden file: $filename"}
    set fp [open $filename r];set content [read $fp];close $fp
    set words [regexp -all -inline {\S+} $content]
    if {[llength $words] != $count} {error "Truncated/incorrect length: $filename"}
    foreach word $words {
        if {![regexp {^[0-9a-fA-F]{1,8}$} $word]} {error "Non-hex memory value in $filename"}
    }
}
proc executable {name} {
    if {$::tcl_platform(platform) eq "windows"} {set name "$name.bat"}
    if {![info exists ::env(XILINX_VIVADO)]} {
        error "XILINX_VIVADO is unset. Run from a Vivado command prompt or set it to your Vivado installation folder."
    }
    set candidate [file join $::env(XILINX_VIVADO) bin $name]
    if {![file exists $candidate]} {error "Vivado executable not found: $candidate"}
    return $candidate
}
proc run_logged {command path} {
    puts "RUN: $command"
    if {[catch {exec {*}$command >$path 2>@1} reason]} {
        if {[file exists $path]} {
            set handle [open $path r]
            set lines [split [read $handle] "\n"]
            close $handle
            puts [join [lrange $lines end-35 end] "\n"]
        }
        error "Command failed: $reason. Inspect $path"
    }
}
set fp [open scripts/rtl_files.txt r]
set sources [split [string trim [read $fp]] "\n"]
close $fp
if {![info exists selected_tests]} {set selected_tests {muldiv filter cpu neighbors fabric system board soc_fault rgb_fabric rgb_system}}
set suite_total 0
set suite_passed 0
set check_total 0
foreach test $selected_tests {
    if {[lsearch -exact {muldiv filter cpu neighbors fabric system board soc_fault rgb_fabric rgb_system} $test] < 0} {error "Unknown test: $test"}
    set bench "tb_$test"
    set test_sources [concat $sources [list "sim/$bench.v"]]
    set global_top {}
    if {$test eq "board"} {
        # [INTEGRATION CHANGE] Supply glbl for real UNISIM board primitives |
        # resolve the vendor global simulation signals | original: no explicit glbl.
        set global_file [file join $::env(XILINX_VIVADO) data verilog src glbl.v]
        if {![file exists $global_file]} {
            error "Vivado global simulation file not found: $global_file"
        }
        lappend test_sources $global_file
        set global_top [list glbl]
    }
    run_logged [concat [list [executable xvlog] -i contracts -i rtl/Santhosh -i sim] $test_sources] "reports/xsim/compile_$test.log"
    # Use actual UNISIM clock primitives for the board bench, never the portable models.
    run_logged [concat [list [executable xelab] $bench] $global_top \
        [list -L unisims_ver -debug typical -s "snapshot_$test"]] "reports/xsim/elaborate_$test.log"
    set configurations [list [list]]
    if {$test eq "cpu"} {
        set configurations {}
        set programs [glob -tails -directory sim/golden cpu_*_end.mem]
        foreach f [lsort $programs] {
            set name [string range $f 4 end-8]
            foreach wait_cycles {0 3} {
                lappend configurations [list -testplusarg "PROG=$name" -testplusarg "WAIT=$wait_cycles"]
            }
        }
    }
    if {$test eq "soc_fault"} {
        set configurations [list [list -testplusarg CASE=fetch] [list -testplusarg CASE=data]]
    }
    set run_number 0
    foreach options $configurations {
        set logfile "reports/xsim/${test}_${run_number}.log"
        # [INTEGRATION CHANGE] Use an options file | preserve equals signs through
        # the Windows batch launcher | original: pass $options directly to xsim.bat.
        set argument_file "reports/xsim/${test}_${run_number}.args"
        set simulator_arguments [concat \
            [list "snapshot_$test" \
                -tclbatch scripts/xsim_run.tcl \
                -log "reports/xsim/${test}_${run_number}_simulator.log"] \
            $options]
        set argument_handle [open $argument_file w]
        fconfigure $argument_handle -encoding utf-8 -translation lf
        foreach argument $simulator_arguments {
            puts $argument_handle $argument
        }
        close $argument_handle
        run_logged [list [executable xsim] -f $argument_file] $logfile
        set fp [open $logfile r];set text [read $fp];close $fp
        if {![regexp {Total tests: ([0-9]+), Passed: ([0-9]+), Failed: ([0-9]+)} $text all count good bad] || $count == 0 || $bad != 0 || [string first "FAIL:" $text] >= 0} {
            error "FAIL $test run $run_number. Inspect $logfile"
        }
        incr suite_total
        incr suite_passed
        incr check_total $count
        puts "PASS: $test $options ($good/$count checks)"
        incr run_number
    }
}
puts "Total tests: $suite_total, Passed: $suite_passed, Failed: [expr {$suite_total-$suite_passed}]"
puts "Individual checks: $check_total"
