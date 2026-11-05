// =============================================================================
// cpu_regfile.v
// Group 18 - Processor                                    Owner: Gudipati Santhosh
//
// 32 x 32-bit register file, two read ports, one write port.
//   - x0 always reads 0 and is never written.
//   - Reads are combinational. If WB writes the register that ID reads in
//     the same cycle, the new value is returned (write-through bypass), so
//     no extra stall is needed for a WB -> ID dependency.
//   - The array is not reset (it starts at 0 after FPGA configuration).
// =============================================================================
`timescale 1ns / 1ps

module cpu_regfile (
    input  wire        clk,
    input  wire [4:0]  read_addr_a,
    input  wire [4:0]  read_addr_b,
    output wire [31:0] read_data_a,
    output wire [31:0] read_data_b,
    input  wire        write_en,
    input  wire [4:0]  write_addr,
    input  wire [31:0] write_data
);

    reg [31:0] registers [1:31];

    integer i;

    initial begin
        for (i = 1; i < 32; i = i + 1)
            registers[i] = 32'd0;
    end

    wire writing = write_en && (write_addr != 5'd0);

    always @(posedge clk) begin
        if (writing)
            registers[write_addr] <= write_data;
    end

    assign read_data_a = (read_addr_a == 5'd0)                      ? 32'd0      :
                         (writing && (write_addr == read_addr_a))   ? write_data :
                                                                      registers[read_addr_a];
    assign read_data_b = (read_addr_b == 5'd0)                      ? 32'd0      :
                         (writing && (write_addr == read_addr_b))   ? write_data :
                                                                      registers[read_addr_b];

endmodule
