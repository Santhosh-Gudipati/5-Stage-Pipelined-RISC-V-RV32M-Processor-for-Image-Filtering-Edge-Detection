// [INTEGRATION CHANGE] New real-peripheral integration test | test bus, memories, control, filter and serial together | original: isolated slave models
`timescale 1ns/1ps
module tb_fabric;
    `include "check.vh"
    `include "g18_contract.vh"
    reg clk=0;always #20 clk=~clk;
    reg rst_n=0,dbus_req=0,dbus_we=0;
    reg [31:0] dbus_addr=0,dbus_wdata=0;
    reg [3:0] dbus_be=15;
    wire dbus_ready,dbus_err;
    wire [31:0] dbus_rdata;
    reg cpu_retire=0,cpu_stall=0;
    reg override_rx=0,serial_rx=1;
    wire uart_tx;
    wire uart_rx=override_rx?serial_rx:uart_tx;
    wire [13:0] soc_led;
    reg [31:0] input_pixels[0:G18_IMG_PIXELS-1],golden[0:G18_IMG_PIXELS-1],addresses[0:G18_IMG_PIXELS-1];
    reg [31:0] coeff[0:8],uart_bytes[0:23],c[0:21];
    reg [31:0] value,first,second,packed_word;
    reg [31:0] strobe_vectors[0:383];
    integer bank,case_number;
    reg [31:0] bank_address;
    integer i,j,mode,waited,total_waits=0,writes=0,watch_frame=0;
    reg [8*120-1:0] filename;
    g18_fabric #(.DMEM_FILE(""),.IMAGE_FILE("")) dut(
        .clk(clk),.rst_n(rst_n),.dbus_req(dbus_req),.dbus_we(dbus_we),
        .dbus_addr(dbus_addr),.dbus_wdata(dbus_wdata),.dbus_be(dbus_be),
        .dbus_ready(dbus_ready),.dbus_err(dbus_err),.dbus_rdata(dbus_rdata),
        .cpu_retire(cpu_retire),.cpu_stall(cpu_stall),.cpu_halted(1'b0),.cpu_fault_code(4'd0),
        .uart_rx(uart_rx),.uart_tx(uart_tx),.soc_led(soc_led));
    task access;
        input wr;input [31:0] addr,data;input [3:0] be;input expected_error;
        output [31:0] response;
        begin
            @(negedge clk);dbus_req=1;dbus_we=wr;dbus_addr=addr;dbus_wdata=data;dbus_be=be;
            waited=0;
            @(posedge clk);
            while(!dbus_ready && waited<G18_IMG_PIXELS*16)begin
                waited=waited+1;@(posedge clk);
            end
            if(!dbus_ready)begin check("bus transaction timeout",0,check_constants[1]);finish_checks;end
            check("bus acceptance/error",dbus_err,expected_error);
            total_waits=total_waits+waited;
            #1;response=dbus_rdata;
            @(negedge clk);dbus_req=0;
        end
    endtask
    task wr;
        input [31:0] addr,data;
        begin access(1,addr,data,15,0,value);end
    endtask
    task rd;
        input [31:0] addr;
        begin access(0,addr,0,15,0,value);end
    endtask
    always @(posedge clk)begin
        if(rst_n && watch_frame && dut.out_px_en && dut.out_px_we)begin
            if(writes>=G18_IMG_PIXELS)begin check("no extra output write",1,check_constants[0]);finish_checks;end
            $sformat(check_name,"frame %0d write %0d address",mode,writes);
            check(check_name,dut.out_px_addr,addresses[writes]);
            check("streamed output pixel",dut.out_px_wdata,golden[writes]);
            writes=writes+1;
        end
    end
    task bad_serial_frame;
        integer bit_number;
        begin
            override_rx=1;serial_rx=1;repeat(217)@(negedge clk);
            serial_rx=0;repeat(217)@(negedge clk);
            for(bit_number=0;bit_number<8;bit_number=bit_number+1)begin
                serial_rx=uart_bytes[2][bit_number];repeat(217)@(negedge clk);
            end
            serial_rx=0;repeat(217)@(negedge clk);
            serial_rx=1;repeat(434)@(negedge clk);override_rx=0;
        end
    endtask
    initial begin
        if($test$plusargs("VCD"))begin $dumpfile("tb_fabric.vcd");$dumpvars(0,tb_fabric);end
        $readmemh("sim/golden/stored_in.mem",input_pixels);
        $readmemh("sim/golden/addresses.mem",addresses);
        $readmemh("sim/golden/custom_coefficients.mem",coeff);
        $readmemh("sim/golden/controls.mem",c);
        $readmemh("sim/golden/strobes.mem",strobe_vectors);
        $readmemh("sim/golden/uart.mem",uart_bytes);
        repeat(4)@(negedge clk);rst_n=1;
        // Endpoints and all byte lanes of real word/image storage.
        wr(32'h10000,c[12]);rd(32'h10000);check("DMEM word",value,c[12]);
        access(1,32'h10000,32'haabbccdd,5,0,value);
        rd(32'h10000);check("DMEM byte strobes",value,c[13]);
        wr(32'h17ffc,c[14]);rd(32'h17ffc);check("DMEM final word",value,c[14]);
        access(0,32'h18000,0,15,1,value);
        access(0,32'h0,0,15,1,value);
        access(0,32'h40000000,0,1,1,value);
        for(i=0;i<16;i=i+1)begin wr(32'h40000300+i*4,addresses[i]);end
        for(i=0;i<16;i=i+1)begin rd(32'h40000300+i*4);check("scratch word",value,addresses[i]);end
        for(bank=0;bank<4;bank=bank+1)begin
            case(bank)
                0:bank_address=32'h10000;
                1:bank_address=G18_IMG_IN_BASE;
                2:bank_address=G18_IMG_HW_BASE;
                3:bank_address=G18_IMG_SW_BASE;
            endcase
            for(case_number=0;case_number<96;case_number=case_number+1)begin
                wr(bank_address,strobe_vectors[case_number*4+1]);
                access(1,bank_address,strobe_vectors[case_number*4+2],strobe_vectors[case_number*4],0,value);
                rd(bank_address);check("all memory byte-enable masks",value,strobe_vectors[case_number*4+3]);
            end
        end
        // Every 4 KiB page has a distinct sentinel in each 64 KiB bank.
        // This catches a forgotten 12-bit slice and overlapping base addresses.
        for(bank=0;bank<3;bank=bank+1)begin
            bank_address=G18_IMG_IN_BASE+bank*G18_IMG_SIZE;
            for(i=0;i<16;i=i+1)begin
                wr(bank_address+i*4096,32'habc00000+bank*256+i);
                wr(bank_address+i*4096+4092,32'hdef00000+bank*256+i);
            end
        end
        for(bank=0;bank<3;bank=bank+1)begin
            bank_address=G18_IMG_IN_BASE+bank*G18_IMG_SIZE;
            for(i=0;i<16;i=i+1)begin
                rd(bank_address+i*4096);check("page start does not alias",value,32'habc00000+bank*256+i);
                rd(bank_address+i*4096+4092);check("page end does not alias",value,32'hdef00000+bank*256+i);
            end
        end
        access(0,G18_IMG_SW_BASE+G18_IMG_SIZE,0,15,1,value);
        for(i=0;i<G18_IMG_PIXELS/4;i=i+1)begin
            packed_word={input_pixels[i*4+3][7:0],input_pixels[i*4+2][7:0],input_pixels[i*4+1][7:0],input_pixels[i*4][7:0]};
            wr(G18_IMG_IN_BASE+i*4,packed_word);
            wr(G18_IMG_SW_BASE+i*4,packed_word);
        end
        for(i=0;i<G18_IMG_PIXELS/4;i=i+1)begin
            packed_word={input_pixels[i*4+3][7:0],input_pixels[i*4+2][7:0],input_pixels[i*4+1][7:0],input_pixels[i*4][7:0]};
            rd(G18_IMG_IN_BASE+i*4);check("input BRAM CPU word",value,packed_word);
            rd(G18_IMG_SW_BASE+i*4);check("software BRAM CPU word",value,packed_word);
        end
        rd(32'h40000018);check("width",value,c[7]);rd(32'h4000001c);check("height",value,c[7]);
        wr(32'h40000008,4);rd(32'h40000004);check("invalid mode sticky error",value,c[4]);
        wr(32'h40000000,4);rd(32'h40000004);check("error cleared",value,c[0]);
        for(mode=0;mode<4;mode=mode+1)begin
            case(mode)
                0:filename="sim/golden/stored_gauss_out.mem";
                1:filename="sim/golden/stored_sharp_out.mem";
                2:filename="sim/golden/stored_sobel_out.mem";
                3:filename="sim/golden/stored_custom_out.mem";
            endcase
            $readmemh(filename,golden);
            wr(32'h40000000,6);wr(32'h40000008,mode);wr(32'h4000000c,mode==3?3:0);
            wr(32'h40000010,128);
            for(j=0;j<9;j=j+1)begin
                wr(32'h40000040+j*4,coeff[j]);rd(32'h40000040+j*4);check("signed coefficient",value,coeff[j]);
            end
            writes=0;watch_frame=1;wr(32'h40000000,1);
            wr(32'h40000008,0);rd(32'h40000004);check("busy configuration lock",value,c[5]);
            wr(32'h40000000,1);rd(32'h40000004);check("busy START rejected",value,c[5]);
            // A CPU access to an image really stalls until the frame completes.
            rd(G18_IMG_IN_BASE);check("CPU image access waited",waited!=0,c[1]);
            check("read after buffer unlock",value,{input_pixels[3][7:0],input_pixels[2][7:0],input_pixels[1][7:0],input_pixels[0][7:0]});
            watch_frame=0;
            check("full frame write count",writes,c[17]);
            rd(32'h40000004);check("DONE/error sticky, busy low",value,c[6]);
            for(i=0;i<G18_IMG_PIXELS/4;i=i+1)begin
                rd(G18_IMG_HW_BASE+i*4);
                for(j=0;j<4;j=j+1)begin
                    $sformat(check_name,"mode %0d output pixel %0d",mode,i*4+j);
                    check(check_name,(value>>(j*8))&255,golden[i*4+j]);
                end
            end
        end
        // Counter snapshot delta and event inputs through the real interconnect.
        rd(32'h40000200);first=value;repeat(100)@(negedge clk);
        rd(32'h40000200);second=value;check("cycle counter delta",second-first,c[16]);
        cpu_retire=1;cpu_stall=1;repeat(17)@(negedge clk);cpu_retire=0;cpu_stall=0;
        rd(32'h40000204);check("retirement counter",value,c[19]);
        rd(32'h40000208);check("stall counter",value,c[19]);
        // Nominal 217-clock divider, physical TX->RX loopback.
        for(i=0;i<8;i=i+1)begin
            wr(32'h40000100,uart_bytes[i]);rd(32'h40000108);check("UART loopback byte",value,uart_bytes[i]);
        end
        for(i=0;i<17;i=i+1)wr(32'h40000100,uart_bytes[i]);
        repeat(2500)@(negedge clk);
        rd(32'h40000104);check("FIFO overflow sticky",(value>>2)&1,c[1]);
        for(i=0;i<16;i=i+1)begin rd(32'h40000108);check("FIFO ordering",value,uart_bytes[i]);end
        wr(32'h4000010c,3);rd(32'h40000104);check("UART clear/recovery",value,c[1]);
        bad_serial_frame;rd(32'h40000104);check("framing error latched",(value>>3)&1,c[1]);
        wr(32'h4000010c,3);wr(32'h40000100,uart_bytes[3]);rd(32'h40000108);check("UART recovery byte",value,uart_bytes[3]);
        // Reset during accelerator activity and UART transmission, then recover.
        wr(32'h40000100,uart_bytes[1]);
        wr(32'h40000000,6);wr(32'h40000000,1);
        wait(dut.window_valid);
        rst_n=0;repeat(4)@(negedge clk);rst_n=1;
        check("reset aborts frame",dut.acc_busy,c[0]);
        rd(32'h40000004);check("reset clears sticky flags",value,c[0]);
        rd(32'h40000010);check("reset restores threshold",value,c[8]);
        wr(32'h4000010c,3);wr(32'h40000100,uart_bytes[2]);rd(32'h40000108);
        check("UART recovery after reset",value,uart_bytes[2]);
        finish_checks;
    end
    initial begin #300000000;check("fabric timeout",0,check_constants[1]);finish_checks;end
endmodule
