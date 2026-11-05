#!/usr/bin/env python3
"""Check Tcl path/list handling using real Tcl and mocked Vivado commands.

Requires Python's tkinter module, but opens no GUI. No synthesis/implementation
or hardware programming is performed. These tests check script arguments and
recovery after a partially created project; they do not replace Vivado testing.
"""
from pathlib import Path
import os
import shutil
import tempfile
import tkinter
import unittest

ROOT = Path(__file__).resolve().parents[1]

MOCK = r'''
namespace eval mock {
    variable current ""
    variable directory ""
    variable files [dict create sources_1 {} constrs_1 {}]
    variable properties [dict create]
    variable additions 0
    variable launches {}
    variable parameters [dict create]
    variable fail_wait 0
}
proc set_param {name value} {dict set ::mock::parameters $name $value}
proc version {args} {return "MOCK VIVADO, NOT AN INSTALLED TOOL"}
proc get_projects {args} {return $::mock::current}
proc current_project {} {return $::mock::current}
proc get_filesets {name} {return $name}
proc get_runs {name} {return $name}
proc get_files {args} {
    set where [lsearch -exact $args -of_objects]
    set fileset [lindex $args [expr {$where+1}]]
    set result [dict get $::mock::files $fileset]
    if {[llength $args] > $where+2} {
        set patterns [lindex $args end]
        set result {}
        foreach path $patterns {
            if {[lsearch -exact [dict get $::mock::files $fileset] $path] >= 0} {lappend result $path}
        }
    }
    return $result
}
proc add_files {args} {
    set where [lsearch -exact $args -fileset]
    set fileset [lindex $args [expr {$where+1}]]
    foreach path [lindex $args end] {
        if {![file exists $path]} {
            error [format {File or Directory '%s' does not exist} $path]
        }
        set path [file normalize $path]
        set previous [dict get $::mock::files $fileset]
        if {[lsearch -exact $previous $path] < 0} {dict lappend ::mock::files $fileset $path}
    }
    incr ::mock::additions
}
proc create_project {name directory args} {
    set ::mock::current $name
    set ::mock::directory [file normalize $directory]
    file mkdir $directory
    set f [open [file join $directory ${name}.xpr] w];puts $f mock;close $f
    foreach run {synth_1 impl_1} {
        file mkdir [file join $directory ${name}.runs $run]
    }
}
proc open_project {path} {
    if {![file exists $path]} {error "Missing project: $path"}
    set ::mock::current [file rootname [file tail $path]]
    set ::mock::directory [file normalize [file dirname $path]]
}
proc set_property {property value objects} {
    dict set ::mock::properties $property [list $value $objects]
}
proc get_property {property object} {
    switch -- $property {
        NAME {return $object}
        DIRECTORY {
            if {$object eq $::mock::current} {return $::mock::directory}
            return [file join $::mock::directory RV32IM_Image_System.runs $object]
        }
        STATUS {return "Complete"}
        SLACK {return 1.0}
        default {error "Unexpected property $property"}
    }
}
proc update_compile_order {args} {}
proc launch_runs {run args} {
    lappend ::mock::launches $run
    if {[lsearch -exact $args write_bitstream] >= 0} {
        set f [open [file join [get_property DIRECTORY $run] top.bit] w]
        puts $f "MOCK TEST DATA, NOT A BITSTREAM";close $f
    }
}
proc wait_on_run {args} {if {$::mock::fail_wait} {error "MOCK synthesis process crash"}}
proc open_run {args} {}
proc close_design {} {}
proc get_timing_paths {args} {return timing_path}
proc get_drc_violations {args} {return {}}
proc mock_report {args} {
    set where [lsearch -exact $args -file]
    if {$where < 0} {error "Missing report filename"}
    set f [open [lindex $args [expr {$where+1}]] w]
    puts $f "All user specified timing constraints are met"
    close $f
}
foreach report {report_utilization report_clock_interaction report_timing_summary
    report_drc report_clock_networks report_cdc check_timing report_pulse_width} {
    interp alias {} $report {} mock_report
}
'''


class Paths(unittest.TestCase):
    def setUp(self):
        self.previous = Path.cwd()
        self.temp = tempfile.TemporaryDirectory(prefix="vivado_paths_")
        self.root = Path(self.temp.name) / "Santhosh Gudipati" / "integrated"
        self.root.mkdir(parents=True)
        for folder in ("rtl", "contracts", "constraints"):
            shutil.copytree(ROOT / folder, self.root / folder)
        (self.root / "firmware").mkdir()
        self.initializers = {}
        for name in ("imem.mem", "dmem.mem", "stored_image.mem"):
            # Unique test bytes make unchanged staging detectable.
            data = (name + " test initialization\n").encode()
            (self.root / "firmware" / name).write_bytes(data)
            self.initializers[name] = data
        (self.root / "scripts").mkdir()
        for name in ("project.tcl", "build_fpga.tcl", "stage_memory.tcl", "rtl_files.txt"):
            shutil.copyfile(ROOT / "scripts" / name, self.root / "scripts" / name)
        self.tcl = tkinter.Tcl()
        self.tcl.eval(MOCK)

    def tearDown(self):
        self.tcl.call("cd", str(self.previous))
        os.chdir(self.previous)
        self.temp.cleanup()

    def source(self, script="project.tcl"):
        self.tcl.call("source", str(self.root / "scripts" / script))

    def sources(self):
        return tuple(self.tcl.splitlist(self.tcl.eval("dict get $::mock::files sources_1")))

    def test_original_unwrapped_filename_reproduces_error(self):
        self.tcl.setvar("test_filename", str(self.root / "rtl/top.v"))
        with self.assertRaisesRegex(tkinter.TclError, "File or Directory"):
            self.tcl.eval("add_files -fileset sources_1 -norecurse $test_filename")

    def test_fresh_project_in_space_containing_directory(self):
        self.source()
        rtl = (self.root / "scripts/rtl_files.txt").read_text().splitlines()
        self.assertEqual(len(self.sources()), len(rtl) + 2 + 3)
        for path in self.sources():
            self.assertTrue(Path(path).is_file())
            self.assertTrue(path.startswith(str(self.root)))
        constraints = self.tcl.splitlist(self.tcl.eval("dict get $::mock::files constrs_1"))
        self.assertEqual(len(constraints), 1)
        include_value = self.tcl.eval("lindex [dict get $::mock::properties include_dirs] 0")
        self.assertEqual(len(self.tcl.splitlist(include_value)), 2)

    def test_rerun_is_idempotent(self):
        self.source()
        previous = self.sources()
        count = self.tcl.getvar("mock::additions")
        self.source()
        self.assertEqual(self.sources(), previous)
        self.assertEqual(self.tcl.getvar("mock::additions"), count)

    def test_partial_project_is_repaired(self):
        self.tcl.call("create_project", "RV32IM_Image_System", str(self.root / "build/vivado"))
        self.tcl.call("add_files", "-fileset", "sources_1", "-norecurse",
                      (str(self.root / "rtl/top.v"),))
        self.source()
        self.assertGreater(len(self.sources()), 30)
        self.assertEqual(self.sources().count(str(self.root / "rtl/top.v")), 1)

    def test_existing_project_is_opened_and_repaired(self):
        project = self.root / "build/vivado/RV32IM_Image_System.xpr"
        project.parent.mkdir(parents=True)
        project.write_text("test fixture")
        self.source()
        self.assertEqual(self.tcl.getvar("mock::current"), "RV32IM_Image_System")
        self.assertGreater(len(self.sources()), 30)

    def test_other_open_project_is_rejected(self):
        self.tcl.setvar("mock::current", "unrelated_project")
        with self.assertRaisesRegex(tkinter.TclError, "Close your current project"):
            self.source()

    def test_missing_source_has_clear_error(self):
        (self.root / "firmware/imem.mem").unlink()
        with self.assertRaisesRegex(tkinter.TclError, "Required project source is missing"):
            self.source()

    def test_build_orchestration_and_memory_staging(self):
        self.source("build_fpga.tcl")
        launches = self.tcl.splitlist(self.tcl.getvar("mock::launches"))
        self.assertEqual(launches, ("synth_1", "impl_1", "impl_1"))
        self.assertEqual(self.tcl.eval("dict get $::mock::parameters general.maxThreads"), "1")
        self.assertEqual(self.tcl.eval("lindex [dict get $::mock::properties STEPS.SYNTH_DESIGN.ARGS.FLATTEN_HIERARCHY] 0"), "none")
        for name, data in self.initializers.items():
            staged = self.root / "build/vivado/RV32IM_Image_System.runs/synth_1/firmware" / name
            self.assertEqual(staged.read_bytes(), data)
        self.assertTrue((self.root / "reports/vivado/routed_timing.rpt").is_file())

    def test_synthesis_pre_hook_in_space_containing_run_directory(self):
        run = self.root / "build/vivado/RV32IM_Image_System.runs/synth_1"
        run.mkdir(parents=True)
        self.tcl.call("cd", str(run))
        self.source("stage_memory.tcl")
        self.assertEqual(self.tcl.eval("dict get $::mock::parameters general.maxThreads"), "1")
        for name, data in self.initializers.items():
            self.assertEqual((run / "firmware" / name).read_bytes(), data)

    def test_synthesis_crash_preserves_logs_and_stops_build(self):
        self.source()
        run = self.root / "build/vivado/RV32IM_Image_System.runs/synth_1"
        (run / "runme.log").write_text("MOCK run transcript")
        (run / "hs_err_pid11648.log").write_text("MOCK exception trace")
        self.tcl.setvar("mock::fail_wait", 1)
        with self.assertRaisesRegex(tkinter.TclError, "MOCK synthesis process crash"):
            self.source("build_fpga.tcl")
        reports = list((self.root / "reports/vivado").glob("synth_1_failure_*"))
        self.assertEqual(len(reports), 1)
        self.assertEqual((reports[0]/"runme.log").read_text(), "MOCK run transcript")
        self.assertEqual((reports[0]/"hs_err_pid11648.log").read_text(), "MOCK exception trace")
        self.assertIn("MOCK synthesis process crash", (reports[0]/"failure.txt").read_text())
        self.assertEqual(self.tcl.splitlist(self.tcl.getvar("mock::launches")), ("synth_1",))


if __name__ == "__main__":
    print("SCRIPT ARGUMENT CHECKS ONLY: Vivado commands are mocked; no synthesis, "
          "timing, bitstream or hardware validation.", flush=True)
    unittest.main(verbosity=2)
