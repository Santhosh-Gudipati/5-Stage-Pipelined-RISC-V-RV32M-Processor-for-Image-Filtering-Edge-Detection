// =============================================================================
// tb_board_top.v
// Group 18 - board testbench                         Owner: Ambati N Nachekketh
//
// nexys_a7_top with simulation-only models of MMCME2_BASE, BUFG and the
// SoC (sim/models/). Checks:
//   - the generated system clock is 25 MHz (40 ns),
//   - rst_n stays low until the MMCM locks and is released afterwards,
//   - LED[14] (ready) and LED[2] (model firmware ready) turn on,
//   - LED[15] heartbeat toggles every 2^HEARTBEAT_BIT clocks,
//   - 64 bytes sent on UART_TXD_IN at 115200 baud come back on UART_RXD_OUT
//     (through the real uart_periph), in order,
//   - pressing CPU_RESETN resets the system and it works again afterwards.
// =============================================================================
`timescale 1ps / 1ps

module tb_board_top;

    reg        CLK100MHZ   = 1'b0;
    reg        CPU_RESETN  = 1'b0;
    reg        UART_TXD_IN = 1'b1;
    wire       UART_RXD_OUT;
    wire [15:0] LED;

    always #5000 CLK100MHZ = ~CLK100MHZ;          // 100 MHz

    nexys_a7_top #(
        .HEARTBEAT_BIT (6)                        // fast heartbeat for simulation
    ) dut (
        .CLK100MHZ    (CLK100MHZ),
        .CPU_RESETN   (CPU_RESETN),
        .UART_TXD_IN  (UART_TXD_IN),
        .UART_RXD_OUT (UART_RXD_OUT),
        .LED          (LED)
    );

    real    bit_ps;
    integer errors = 0;

    // ---- Laptop transmitter --------------------------------------------------------
    task laptop_send;
        input [7:0] value;
        integer n;
        begin
            UART_TXD_IN = 1'b0;
            #(bit_ps);
            for (n = 0; n < 8; n = n + 1) begin
                UART_TXD_IN = value[n];
                #(bit_ps);
            end
            UART_TXD_IN = 1'b1;
            #(bit_ps);
        end
    endtask

    // ---- Laptop receiver -------------------------------------------------------------
    reg [7:0] received [0:255];
    integer   received_count = 0;
    integer   k;
    reg [7:0] value_in;

    initial begin
        forever begin
            @(negedge UART_RXD_OUT);
            #(bit_ps / 2);
            if (UART_RXD_OUT == 1'b0) begin
                for (k = 0; k < 8; k = k + 1) begin
                    #(bit_ps);
                    value_in[k] = UART_RXD_OUT;
                end
                #(bit_ps);
                if (UART_RXD_OUT !== 1'b1) begin
                    $display("ERROR: bad stop bit from the FPGA");
                    errors = errors + 1;
                end
                received[received_count] = value_in;
                received_count = received_count + 1;
            end
        end
    end

    // ---- Clock period measurement ------------------------------------------------------
    time t_first;
    time t_second;
    integer toggles = 0;
    reg     last_heartbeat = 1'b0;

    always @(posedge dut.clk) begin
        if (LED[15] !== last_heartbeat) begin
            toggles = toggles + 1;
            last_heartbeat = LED[15];
        end
    end

    reg [7:0] sent [0:255];
    integer i;
    integer seed = 7;

    initial begin
        bit_ps = 1.0e12 / 115200.0;

        #2_000_000;                               // button held for 2 us
        if (dut.rst_n !== 1'b0) begin
            $display("ERROR: rst_n not low while the button is pressed");
            errors = errors + 1;
        end
        CPU_RESETN = 1'b1;

        // rst_n must stay low until the MMCM model locks.
        wait (dut.mmcm_locked === 1'b1);
        if (dut.rst_n !== 1'b0) begin
            $display("ERROR: reset released before lock");
            errors = errors + 1;
        end
        wait (dut.rst_n === 1'b1);

        @(posedge dut.clk);
        t_first = $time;
        @(posedge dut.clk);
        t_second = $time;
        if (t_second - t_first != 40000) begin
            $display("ERROR: system clock period %0t ps, expected 40000 ps", t_second - t_first);
            errors = errors + 1;
        end

        // Heartbeat bit 6 toggles every 64 clocks (2.56 us): wait 12 us.
        #12_000_000;
        if (LED[14] !== 1'b1 || LED[2] !== 1'b1 || LED[3] !== 1'b0) begin
            $display("ERROR: LED status after reset is %b", LED);
            errors = errors + 1;
        end
        if (toggles < 3) begin
            $display("ERROR: heartbeat LED is not toggling");
            errors = errors + 1;
        end

        // Echo test: 64 bytes, back to back.
        for (i = 0; i < 64; i = i + 1) begin
            sent[i] = (i < 2) ? (i == 0 ? 8'h00 : 8'hFF) : $random(seed);
            laptop_send(sent[i]);
        end
        #(bit_ps * 30);
        if (received_count != 64) begin
            $display("ERROR: %0d bytes echoed, expected 64", received_count);
            errors = errors + 1;
        end
        for (i = 0; i < received_count; i = i + 1)
            if (received[i] !== sent[i]) begin
                $display("ERROR: echo byte %0d is %h, expected %h", i, received[i], sent[i]);
                errors = errors + 1;
            end

        // Press the reset button, release it and check the system again.
        CPU_RESETN = 1'b0;
        #1_000_000;
        if (LED[14] !== 1'b0) begin
            $display("ERROR: LED[14] still on during reset");
            errors = errors + 1;
        end
        CPU_RESETN = 1'b1;
        wait (dut.rst_n === 1'b1);
        #1_000_000;
        received_count = 0;
        laptop_send(8'h5C);
        #(bit_ps * 12);
        if (received_count != 1 || received[0] !== 8'h5C) begin
            $display("ERROR: echo after reset button failed");
            errors = errors + 1;
        end

        $display("COVER board clock_period_ps=%0t heartbeat_toggles=%0d echoed_bytes=65 reset_button_presses=2",
                 t_second - t_first, toggles);
        if (errors != 0)
            $fatal(1, "FAIL tb_board_top: %0d errors", errors);
        $display("PASS tb_board_top: 25 MHz clock, reset release after lock, LEDs and 115200-baud echo correct");
        $finish;
    end

    initial begin
        #100_000_000_000;
        $fatal(1, "TIMEOUT tb_board_top");
    end

endmodule
