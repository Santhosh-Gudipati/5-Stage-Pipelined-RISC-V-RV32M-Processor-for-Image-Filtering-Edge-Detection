`timescale 1ns/1ps
// Production C executes on the real RV32IM CPU with physical UART RTL.
// Default uses the actual board divider 217. No host endpoint/math mock.
module tb_rgb_system;
    parameter DIVIDER=217;
    reg clk=0;always #20 clk=~clk;
    reg rst_n=0,uart_rx=1;
    wire uart_tx;
    wire [13:0] leds;
    reg [31:0] source[0:12287],expected[0:12287],cfg[0:11],header[0:8];
    reg [7:0] received;
    reg [31:0] value;
    reg [8*160-1:0] filename;
    integer passed=0,failed=0,i,j,k,run_index,case_index,frames=0,writes=0;
    integer clocks=0,swfile,hwfile;
    reg watch=0;
    g18_soc #(.UART_DIVIDER(DIVIDER)) dut(
        .clk(clk),.rst_n(rst_n),.uart_rx(uart_rx),.uart_tx(uart_tx),.soc_led(leds));
    task check;
        input [8*100-1:0] name;
        input [31:0] got,want;
        begin
            if((^got !== 1'bx) && got===want)passed=passed+1;
            else begin
                failed=failed+1;
                if(failed<20)$display("FAIL: %0s run=%0d sample=%0d got=%h expected=%h",name,run_index,i,got,want);
            end
        end
    endtask
    task finish_checks;
        begin
            $display("Total tests: %0d, Passed: %0d, Failed: %0d",passed+failed,passed,failed);
            $finish;
        end
    endtask
    task send_byte;
        input [7:0] data;
        integer bit_index;
        begin
            @(negedge clk);uart_rx=0;repeat(DIVIDER)@(negedge clk);
            for(bit_index=0;bit_index<8;bit_index=bit_index+1)begin
                uart_rx=data[bit_index];repeat(DIVIDER)@(negedge clk);
            end
            uart_rx=1;repeat(DIVIDER)@(negedge clk);
        end
    endtask
    task receive_byte;
        output [7:0] data;
        integer bit_index,elapsed;
        begin
            elapsed=0;
            while(uart_tx!==0 && elapsed<30000000)begin @(negedge clk);elapsed=elapsed+1;end
            if(elapsed==30000000)begin check("UART response timeout",0,1);finish_checks;end
            repeat(DIVIDER/2)@(negedge clk);check("UART start bit",uart_tx,0);
            for(bit_index=0;bit_index<8;bit_index=bit_index+1)begin
                repeat(DIVIDER)@(negedge clk);data[bit_index]=uart_tx;
            end
            repeat(DIVIDER)@(negedge clk);check("UART stop bit",uart_tx,1);
            repeat(DIVIDER-DIVIDER/2)@(negedge clk);
        end
    endtask
    task expect_tag;
        input [31:0] tag;
        integer pos;
        begin
            for(pos=0;pos<4;pos=pos+1)begin
                receive_byte(received);check("protocol tag",received,(tag>>(24-pos*8))&255);
            end
        end
    endtask
    task receive_word;
        output [31:0] word_value;
        integer pos;
        reg [7:0] byte_value;
        begin
            word_value=0;
            for(pos=0;pos<4;pos=pos+1)begin
                receive_byte(byte_value);word_value=word_value|({24'd0,byte_value}<<(8*pos));
            end
        end
    endtask
    always @(posedge clk)begin
        if(rst_n)begin
            clocks=clocks+1;
            if(dut.cpu_halted)begin
                $display("CPU FAULT code=%0d PC=%h instruction=%h",dut.cpu_fault_code,dut.cpu_fault_pc,dut.cpu.e_instr);
                check("CPU remains running",1,0);finish_checks;
            end
            if(watch)begin
                if(dut.fabric.acc_start)begin
                    check("RGB FORMAT selected by actual firmware",dut.fabric.cfg_rgb,1);
                    writes=0;
                end
                if(dut.fabric.out_px_en && dut.fabric.out_px_we)begin
                    check("CPU-started output address",dut.fabric.out_px_addr,writes);
                    if(writes<12288)check("CPU-started accelerator sample",dut.fabric.out_px_wdata,expected[writes]);
                    else check("no extra RGB output",1,0);
                    writes=writes+1;
                end
                if(dut.fabric.acc_done)begin
                    check("one complete RGB frame per command",writes,12288);frames=frames+1;
                end
            end
        end
    end
    initial begin
        $display("UART TEST DIVIDER=%0d; board divider=217; system clock=25 MHz",DIVIDER);
        repeat(5)@(negedge clk);rst_n=1;
        expect_tag("OK18");check("firmware ready",leds[2],1);
        $display("MEASURE RGB boot_clocks=%0d",clocks);$fflush();
        $readmemh("sim/rgb/input_0.mem",source);
        send_byte("V");for(i=0;i<12288;i=i+1)send_byte(source[i]);
        expect_tag("VOK2");
        for(i=0;i<12288;i=i+1)
            check("complete planar RGB upload stored by real CPU",(dut.fabric.input_image.memory[i/4]>>((i%4)*8))&255,source[i]);
        // One upload, then Gaussian/sharpen/luminance Sobel/custom/identity.
        for(run_index=0;run_index<5;run_index=run_index+1)begin
            case(run_index)
                0:case_index=0;
                1:case_index=1;
                2:case_index=3;
                3:case_index=7;
                default:case_index=6;
            endcase
            $sformat(filename,"sim/rgb/config_%0d.mem",case_index);$readmemh(filename,cfg);
            $sformat(filename,"sim/rgb/output_%0d.mem",case_index);$readmemh(filename,expected);
            send_byte("F");for(i=0;i<9;i=i+1)send_byte(cfg[3+i]);expect_tag("FOK!");
            watch=1;
            send_byte("C");send_byte(cfg[0]);send_byte(cfg[1]);send_byte(cfg[2][7:0]);send_byte(cfg[2][15:8]);
            expect_tag("RGB2");
            for(i=0;i<9;i=i+1)receive_word(header[i]);
            check("header mode",header[0],cfg[0]);check("header threshold",header[1],cfg[2]);
            check("header shift",header[2],cfg[1]);check("CPU filter timed",header[3]>0,1);
            check("accelerator body timed",header[4]>0,1);
            check("path includes body",header[5]>=header[4],1);
            check("zero RGB pixel mismatches",header[6],0);
            check("zero channel sample mismatches",header[7],0);
            check("driver success",header[8],0);
            $display("MEASURE RGB run=%0d mode=%0d shift=%0d threshold=%0d software_cycles=%0d accelerator_cycles=%0d path_cycles=%0d pixel_mismatches=%0d sample_mismatches=%0d",run_index,cfg[0],cfg[1],cfg[2],header[3],header[4],header[5],header[6],header[7]);$fflush();
            $sformat(filename,"reports/executed/rgb_%0d_software.hex",run_index);swfile=$fopen(filename,"w");
            $sformat(filename,"reports/executed/rgb_%0d_hardware.hex",run_index);hwfile=$fopen(filename,"w");
            for(k=0;k<2;k=k+1)begin
                for(i=0;i<12288;i=i+1)begin
                    receive_byte(received);check("downloaded real CPU/hardware RGB sample",received,expected[i]);
                    if(k==0)$fdisplay(swfile,"%02x",received);else $fdisplay(hwfile,"%02x",received);
                end
            end
            $fclose(swfile);$fclose(hwfile);
            watch=0;check("no RX overflow",leds[3],0);
        end
        check("five commands completed five RGB frames",frames,5);
        // Legacy command after RGB must select gray and keep RES1 framing.
        send_byte("R");send_byte(3);send_byte(0);send_byte(128);send_byte(0);
        expect_tag("RES1");
        for(i=0;i<7;i=i+1)receive_word(value);
        check("legacy mismatch count after RGB",value,0);
        for(k=0;k<2;k=k+1)for(i=0;i<4096;i=i+1)begin
            receive_byte(received);check("legacy identity after RGB",received,source[i]);
        end
        check("legacy selects gray FORMAT",dut.fabric.cfg_rgb,0);
        finish_checks;
    end
    // Count 30 seconds at 25 MHz without a large unsized delay literal.
    // XSim v2025.2 was observed to fire the previous #30000000000 at time 0.
    initial begin
        repeat (750000000) @(posedge clk);
        check("RGB full system timeout",0,1);
        finish_checks;
    end
endmodule
