// =============================================================================
// g18_soc_model.v                       *** SIMULATION-ONLY MODEL ***
// Group 18 - board test support                      Owner: Ambati N Nachekketh
//
// Stand-in for the future integrated SoC (module name g18_soc, ports from
// contract section 9). It is NOT the real SoC: there is no processor here.
// A small state machine plays the role of firmware and uses the real
// uart_periph through its slave port:
//     poll STATUS -> if RX_AVAIL: read RXDATA -> write the byte to TXDATA
// so every byte from the laptop is echoed back. soc_led bit2 ("firmware
// ready") is 1 after reset, bit3 shows RX_OVERFLOW, all other bits are 0.
// =============================================================================
`timescale 1ns / 1ps

module g18_soc (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        uart_rx,
    output wire        uart_tx,
    output wire [13:0] soc_led
);

    `include "g18_contract.vh"

    reg         s_req;
    reg         s_we;
    reg  [3:0]  s_addr;
    reg  [31:0] s_wdata;
    wire        s_ready;
    wire [31:0] s_rdata;
    wire        rx_overflow;
    wire        rx_frame_error;

    uart_periph #(
        .CLKS_PER_BIT (G18_UART_CLKS_PER_BIT)
    ) uart (
        .clk            (clk),
        .rst_n          (rst_n),
        .s_req          (s_req),
        .s_we           (s_we),
        .s_addr         (s_addr),
        .s_be           (4'hF),
        .s_wdata        (s_wdata),
        .s_ready        (s_ready),
        .s_rdata        (s_rdata),
        .uart_rx        (uart_rx),
        .uart_tx        (uart_tx),
        .rx_overflow    (rx_overflow),
        .rx_frame_error (rx_frame_error)
    );

    // "Firmware" state machine
    localparam [2:0] POLL       = 3'd0;
    localparam [2:0] POLL_DATA  = 3'd1;
    localparam [2:0] READ       = 3'd2;
    localparam [2:0] READ_DATA  = 3'd3;
    localparam [2:0] WRITE      = 3'd4;

    reg [2:0] state;
    reg [7:0] echo_byte;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state     <= POLL;
            s_req     <= 1'b0;
            s_we      <= 1'b0;
            s_addr    <= 4'd0;
            s_wdata   <= 32'd0;
            echo_byte <= 8'd0;
        end else begin
            case (state)
                POLL: begin                      // read STATUS
                    s_req  <= 1'b1;
                    s_we   <= 1'b0;
                    s_addr <= G18_UART_STATUS;
                    if (s_req && s_ready) begin
                        s_req <= 1'b0;
                        state <= POLL_DATA;
                    end
                end
                POLL_DATA: begin                 // STATUS data valid now
                    state <= s_rdata[1] ? READ : POLL;
                end
                READ: begin                      // read RXDATA
                    s_req  <= 1'b1;
                    s_we   <= 1'b0;
                    s_addr <= G18_UART_RXDATA;
                    if (s_req && s_ready) begin
                        s_req <= 1'b0;
                        state <= READ_DATA;
                    end
                end
                READ_DATA: begin
                    echo_byte <= s_rdata[7:0];
                    state     <= WRITE;
                end
                WRITE: begin                     // write TXDATA (waits while busy)
                    s_req   <= 1'b1;
                    s_we    <= 1'b1;
                    s_addr  <= G18_UART_TXDATA;
                    s_wdata <= {24'd0, echo_byte};
                    if (s_req && s_ready) begin
                        s_req <= 1'b0;
                        state <= POLL;
                    end
                end
                default: state <= POLL;
            endcase
        end
    end

    assign soc_led = {10'd0, rx_overflow, 1'b1, 2'b00};

endmodule
