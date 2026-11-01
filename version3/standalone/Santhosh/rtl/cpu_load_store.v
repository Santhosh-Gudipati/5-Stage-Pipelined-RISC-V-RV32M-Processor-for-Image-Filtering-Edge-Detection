// =============================================================================
// cpu_load_store.v
// Group 18 - Processor                                    Owner: Gudipati Santhosh
//
// Byte-lane handling for the data bus (contract 2.2). Combinational.
//   Store side (EX): byte enables and lane-shifted write data, alignment.
//   Load side  (WB): select the lanes of the 32-bit read word and sign- or
//                    zero-extend.
// =============================================================================
`timescale 1ns / 1ps

module cpu_load_store (
    // Store / address side
    input  wire [1:0]  size,             // 0 byte, 1 half, 2 word
    input  wire [1:0]  address_low,
    input  wire [31:0] store_value,
    output reg  [3:0]  byte_enable,
    output wire [31:0] store_data,
    output wire        misaligned,

    // Load side
    input  wire [1:0]  load_size,
    input  wire        load_unsigned,
    input  wire [1:0]  load_address_low,
    input  wire [31:0] read_word,
    output reg  [31:0] load_value
);

    `include "cpu_defs.vh"

    // ---- Store side ------------------------------------------------------------------
    always @* begin
        case (size)
            SIZE_BYTE: byte_enable = 4'b0001 << address_low;
            SIZE_HALF: byte_enable = 4'b0011 << address_low;
            default:   byte_enable = 4'b1111;
        endcase
    end

    assign store_data = store_value << {address_low, 3'b000};

    assign misaligned = ((size == SIZE_HALF) && address_low[0]) ||
                        ((size == SIZE_WORD) && (address_low != 2'b00));

    // ---- Load side -------------------------------------------------------------------
    wire [31:0] shifted = read_word >> {load_address_low, 3'b000};

    always @* begin
        case (load_size)
            SIZE_BYTE: load_value = load_unsigned ? {24'd0, shifted[7:0]}
                                                  : {{24{shifted[7]}}, shifted[7:0]};
            SIZE_HALF: load_value = load_unsigned ? {16'd0, shifted[15:0]}
                                                  : {{16{shifted[15]}}, shifted[15:0]};
            default:   load_value = read_word;
        endcase
    end

endmodule
