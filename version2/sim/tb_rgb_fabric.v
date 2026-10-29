`timescale 1ns/1ps
// Real register/interconnect/BRAM/controller/MAC integration; no CPU mock math.
module tb_rgb_fabric;
    reg clk=0; always #20 clk=~clk;
    reg rst_n=0, req=0, we=0;
    reg [31:0] addr=0,wdata=0;
    reg [3:0] be=15;
    wire ready,err;
    wire [31:0] rdata;
    wire uart_tx;
    wire [13:0] leds;
    reg [31:0] source[0:12287],expected[0:12287],cfg[0:11];
    reg [31:0] value,packed_word,base,saved;
    reg [8*160-1:0] filename;
    integer i,j,n,ch,bank,endpoint,waited;
    integer passed=0,failed=0,writes=0,done_count=0,busy_cycles=0;
    reg watch=0;
    g18_fabric #(.DMEM_FILE(""),.IMAGE_FILE("")) dut(
        .clk(clk),.rst_n(rst_n),.dbus_req(req),.dbus_we(we),
        .dbus_addr(addr),.dbus_wdata(wdata),.dbus_be(be),
        .dbus_ready(ready),.dbus_err(err),.dbus_rdata(rdata),
        .cpu_retire(1'b0),.cpu_stall(1'b0),.cpu_halted(1'b0),
        .cpu_fault_code(4'd0),.uart_rx(1'b1),.uart_tx(uart_tx),.soc_led(leds));
    task check;
        input [8*100-1:0] name;
        input [31:0] got,want;
        begin
            if((^got !== 1'bx) && got===want) passed=passed+1;
            else begin
                failed=failed+1;
                if(failed<25) $display("FAIL: %0s case=%0d writes=%0d got=%h expected=%h",name,n,writes,got,want);
            end
        end
    endtask
    task finish_checks;
        begin
            $display("Total tests: %0d, Passed: %0d, Failed: %0d",passed+failed,passed,failed);
            $finish;
        end
    endtask
    task access;
        input wr;
        input [31:0] address,data;
        input [3:0] strobes;
        input expected_error;
        begin
            @(negedge clk);req=1;we=wr;addr=address;wdata=data;be=strobes;
            @(posedge clk);waited=0;
            while(!ready && waited<300000) begin waited=waited+1;@(posedge clk);end
            if(!ready)begin check("bus timeout",0,1);finish_checks;end
            check("bus acceptance/error",err,expected_error);
            #1;value=rdata;
            @(negedge clk);req=0;
        end
    endtask
    task wr;
        input [31:0] address,data;
        begin access(1,address,data,15,0);end
    endtask
    task rd;
        input [31:0] address;
        begin access(0,address,0,15,0);end
    endtask
    task reset_controller;
        begin
            @(negedge clk);rst_n=0;repeat(3)@(negedge clk);rst_n=1;
            #1;check("reset aborts RGB and drops BUSY",dut.acc_busy,0);
            rd(32'h40000020);check("reset restores grayscale FORMAT",value,0);
            rd(32'h40000004);check("reset clears DONE/ERROR",value,0);
        end
    endtask
    always @(posedge clk) begin
        if(rst_n && watch)begin
            if(dut.acc_start) begin writes=0;done_count=0;busy_cycles=0;end
            if(dut.acc_busy)busy_cycles=busy_cycles+1;
            if(dut.out_px_en && dut.out_px_we)begin
                check("no extra sample",writes<12288,1);
                if(writes<12288)begin
                    check("monotonic planar output address",dut.out_px_addr,writes);
                    check("sample equals independent RGB oracle",dut.out_px_wdata,expected[writes]);
                end
                writes=writes+1;
            end
            if(dut.acc_done)begin
                check("DONE coincides with final output write",dut.out_px_en && dut.out_px_we,1);
                check("DONE only after full RGB image",writes,12288);
                done_count=done_count+1;
            end
        end
    end
    initial begin
        repeat(4)@(negedge clk);rst_n=1;
        // First and last words of every plane in all three physical buffers.
        for(bank=0;bank<3;bank=bank+1)begin
            base=32'h20000+bank*32'h4000;
            for(ch=0;ch<3;ch=ch+1)begin
                for(endpoint=0;endpoint<2;endpoint=endpoint+1)begin
                    saved=32'h11223344+bank*32'h1000000+ch*32'h10000+endpoint;
                    wr(base+ch*4096+endpoint*4092,saved);
                    rd(base+ch*4096+endpoint*4092);check("independent plane endpoint",value,saved);
                    access(1,base+ch*4096+endpoint*4092,32'h00ab00cd,5,0);
                    rd(base+ch*4096+endpoint*4092);
                    check("endpoint byte enables preserve other lanes",value,(saved&32'hff00ff00)|32'h00ab00cd);
                end
            end
        end
        for(bank=0;bank<3;bank=bank+1)begin
            base=32'h20000+bank*32'h4000;
            for(ch=0;ch<3;ch=ch+1)begin
                for(endpoint=0;endpoint<2;endpoint=endpoint+1)begin
                    saved=32'h11223344+bank*32'h1000000+ch*32'h10000+endpoint;
                    rd(base+ch*4096+endpoint*4092);
                    check("all plane endpoints retained without alias",value,(saved&32'hff00ff00)|32'h00ab00cd);
                end
            end
            access(0,base+32'h3000,0,15,1);
            access(1,base+32'h3ffc,32'hdeadbeef,15,1);
        end
        wr(32'h40000020,2);rd(32'h40000004);check("invalid FORMAT rejected",value,4);
        rd(32'h40000020);check("invalid FORMAT preserves old value",value,0);
        for(n=0;n<16;n=n+1)begin
            $sformat(filename,"sim/rgb/input_%0d.mem",n);$readmemh(filename,source);
            $sformat(filename,"sim/rgb/output_%0d.mem",n);$readmemh(filename,expected);
            $sformat(filename,"sim/rgb/config_%0d.mem",n);$readmemh(filename,cfg);
            for(i=0;i<3072;i=i+1)begin
                packed_word={source[i*4+3][7:0],source[i*4+2][7:0],source[i*4+1][7:0],source[i*4][7:0]};
                wr(32'h20000+i*4,packed_word);
            end
            if(n==0)begin
                wr(32'h40000020,1);wr(32'h40000008,2);wr(32'h40000000,1);
                wait(dut.controller.state==4);reset_controller;
                rd(32'h20000);check("input retained across reset",value,{source[3][7:0],source[2][7:0],source[1][7:0],source[0][7:0]});
                wr(32'h40000020,1);wr(32'h40000008,0);wr(32'h40000000,1);
                wait(dut.controller.channel==1 && dut.controller.core_busy);reset_controller;
            end
            wr(32'h40000000,6);wr(32'h40000020,1);
            wr(32'h40000008,cfg[0]);wr(32'h4000000c,cfg[1]);wr(32'h40000010,cfg[2]);
            for(j=0;j<9;j=j+1)wr(32'h40000040+j*4,cfg[3+j]);
            watch=1;wr(32'h40000000,1);
            wr(32'h40000020,0);check("FORMAT locked across complete RGB run",dut.cfg_rgb,1);
            wr(32'h40000000,1);
            // Real CPU-side request must remain stalled through all channels.
            rd(n%2 ? 32'h24000 : 32'h20000);
            check("image CPU request waited for RGB completion",waited>100000,1);
            #1;watch=0;
            check("full RGB write count",writes,12288);check("single external DONE",done_count,1);
            rd(32'h40000014);check("CYCLES equals observed full BUSY interval",value,busy_cycles);
            $display("MEASURE RGB case=%0d mode=%0d shift=%0d threshold=%0d busy_cycles=%0d",n,cfg[0],cfg[1],cfg[2],value);
            rd(32'h40000004);check("DONE and busy-write error sticky",value,6);
            for(i=0;i<3072;i=i+1)begin
                rd(32'h24000+i*4);
                for(j=0;j<4;j=j+1)check("stored hardware RGB sample",(value>>(j*8))&255,expected[i*4+j]);
                rd(32'h20000+i*4);
                for(j=0;j<4;j=j+1)check("original RGB input retained",(value>>(j*8))&255,source[i*4+j]);
            end
        end
        finish_checks;
    end
    initial begin #1000000000;check("RGB fabric timeout",0,1);finish_checks;end
endmodule
