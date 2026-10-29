`timescale 1ns/1ps
module tb_timeout_smoke;
    tb_rgb_system rgb_test();
    tb_system gray_test();
    initial begin
        repeat (100) @(posedge rgb_test.clk);
        #1;
        if ($time != 3981) $display("FAIL watchdog smoke: wrong clock time %0t",$time);
        else if (rgb_test.dut.cpu_halted || gray_test.dut.cpu_halted)
            $display("FAIL watchdog smoke: CPU fault in startup");
        else $display("PASS watchdog smoke: both real testbenches advanced past reset to %0t; no time-zero timeout",$time);
        $finish;
    end
endmodule
