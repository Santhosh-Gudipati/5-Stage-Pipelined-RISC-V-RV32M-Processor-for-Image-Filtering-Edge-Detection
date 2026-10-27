// =============================================================================
// tb_neighbor_addr.v
// Group 18 - Gowtham's testbench          Owner: Thotakura Gowtham Vijay Kasyap
//
// Exhaustive check of neighbor_addr: all 4096 pixels x 9 taps (36,864 cases)
// against reference/frame_reference.py (neighbor_vectors.txt), including the
// border flag of every pixel.
// =============================================================================
`timescale 1ns / 1ps

module tb_neighbor_addr;

    reg  [5:0]  row;
    reg  [5:0]  col;
    reg  [3:0]  tap;
    wire        is_border;
    wire [11:0] addr;

    neighbor_addr dut (
        .row       (row),
        .col       (col),
        .tap       (tap),
        .is_border (is_border),
        .addr      (addr)
    );

    integer file;
    integer status;
    integer v_row, v_col, v_tap, v_addr, v_border;
    integer cases   = 0;
    integer errors  = 0;
    integer borders = 0;

    initial begin
        file = $fopen("neighbor_vectors.txt", "r");
        if (file == 0)
            $fatal(1, "FAIL tb_neighbor_addr: cannot open neighbor_vectors.txt");

        while (!$feof(file)) begin
            status = $fscanf(file, "%d %d %d %d %d\n", v_row, v_col, v_tap, v_addr, v_border);
            if (status == 5) begin
                row = v_row;
                col = v_col;
                tap = v_tap;
                #1;
                if (is_border !== v_border[0]) begin
                    $display("ERROR: (%0d,%0d) border flag %0d, expected %0d", v_row, v_col, is_border, v_border);
                    errors = errors + 1;
                end
                // Interior pixels must give the exact neighbour; for border
                // pixels the address is unused but still well defined.
                if (addr !== v_addr) begin
                    $display("ERROR: (%0d,%0d) tap %0d address %0d, expected %0d",
                             v_row, v_col, v_tap, addr, v_addr);
                    errors = errors + 1;
                end
                cases = cases + 1;
                if (v_border && v_tap == 0)
                    borders = borders + 1;
            end
        end
        $fclose(file);

        $display("COVER neighbor cases=%0d border_pixels=%0d interior_pixels=%0d",
                 cases, borders, cases / 9 - borders);
        if (errors != 0 || cases != 36864)
            $fatal(1, "FAIL tb_neighbor_addr: %0d errors in %0d cases", errors, cases);
        $display("PASS tb_neighbor_addr: all %0d pixel/tap addresses and border flags correct", cases);
        $finish;
    end

endmodule
