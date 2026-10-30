# Safe, idempotent watchdog hotfix for an already-extracted RGB v2 project.
# Source this file from the Vivado Tcl Console, then rerun rgb_system.
set timeout_root [file normalize [file join [file dirname [info script]] ..]]
foreach {relative_name old_expression new_expression} {
    sim/tb_rgb_system.v {#30000000000;} {repeat (750000000) @(posedge clk);}
    sim/tb_system.v {#5000000000;} {repeat (125000000) @(posedge clk);}
} {
    set timeout_path [file join $timeout_root $relative_name]
    set timeout_handle [open $timeout_path r]
    set timeout_content [read $timeout_handle]
    close $timeout_handle
    if {[string first $old_expression $timeout_content] >= 0} {
        file copy -force $timeout_path "${timeout_path}.before_watchdog_fix"
        set timeout_content [string map [list $old_expression $new_expression] $timeout_content]
        set timeout_handle [open $timeout_path w]
        puts -nonewline $timeout_handle $timeout_content
        close $timeout_handle
        puts "Fixed watchdog: $relative_name"
    } elseif {[string first $new_expression $timeout_content] >= 0} {
        puts "Watchdog already fixed: $relative_name"
    } else {
        error "Unexpected watchdog contents in $relative_name; file left unchanged"
    }
}
