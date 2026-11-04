// [INTEGRATION CHANGE] New common checker | one consistent self-checking report format | original: no common checker
reg [31:0] check_constants [0:21];
initial $readmemh("sim/golden/controls.mem",check_constants);
integer passed = 0;
integer failed = 0;
reg [8*160-1:0] check_name;
task check;
    input [8*160-1:0] name;
    input [31:0] actual;
    input [31:0] expected;
    begin
        if ((^actual !== 1'bx) && (^expected !== 1'bx) && (actual === expected)) begin
            passed = passed + 1;
            if ($test$plusargs("VERBOSE")) $display("PASS: %0s", name);
        end else begin
            failed = failed + 1;
            $display("FAIL: %0s (got %h, expected %h)", name, actual, expected);
        end
    end
endtask
task finish_checks;
    begin
        $display("Total tests: %0d, Passed: %0d, Failed: %0d", passed+failed, passed, failed);
        $finish;
    end
endtask
