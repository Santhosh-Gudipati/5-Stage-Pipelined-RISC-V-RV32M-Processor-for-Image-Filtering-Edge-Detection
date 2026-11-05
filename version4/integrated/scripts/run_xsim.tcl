# Compatibility entry point; use the Windows-safe response-file launcher.
set root [file normalize [file join [file dirname [info script]] ..]]
cd $root
source ./scripts/run_xsim_fixed.tcl
