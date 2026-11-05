# [INTEGRATION CHANGE] New integration build/verification tooling | reproduce this combined project | original: no corresponding integrated script
# Synthesis pre-hook: executed in the actual synth process working directory.
# Runs inside the spawned synthesis process: a GUI-session setting alone
# need not apply to that process. This documented setting limits RTL threads.
set_param general.maxThreads 1
set init_root [file normalize [file join [file dirname [info script]] ..]]
file mkdir firmware
foreach name {imem.mem dmem.mem stored_image.mem} {
    file copy -force [file join $init_root firmware $name] [file join [pwd] firmware $name]
}
puts "Staged real instruction/data/image initialization in [pwd]/firmware"
