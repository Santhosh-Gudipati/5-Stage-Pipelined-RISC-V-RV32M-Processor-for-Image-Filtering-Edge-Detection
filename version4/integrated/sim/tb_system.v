// [INTEGRATION CHANGE] New complete C-on-CPU end-to-end test | exercise actual pipeline, bus, BRAM, filters and UART protocol | original: no integrated execution test
`timescale 1ns/1ps
module tb_system;
    `include "check.vh"
    `include "g18_contract.vh"
    integer transfer_begin, upload_done, run_begin, status_reads=0, watch_driver=0, launch_clock=0;
    reg [31:0] timing_address[0:0];
    integer timing_index;
    reg clk=0;always #20 clk=~clk;
    reg rst_n=0,uart_rx=1;
    wire uart_tx;
    wire [13:0] soc_led;
    reg [31:0] c[0:21],boot[0:3],ping[0:3],startup[0:5],startup_bytes[0:23];
    reg [31:0] test_tag[0:3],run_tag[0:3],upload_tag[0:3],coeff_tag[0:3];
    reg [31:0] error_tag[0:3],error_unknown[0:3],error_config[0:3];
    reg [31:0] source[0:G18_IMG_PIXELS-1],coeff[0:8],frame_cycles[0:0];
    reg [31:0] stored_g[0:G18_IMG_PIXELS-1],stored_s[0:G18_IMG_PIXELS-1],stored_e[0:G18_IMG_PIXELS-1];
    reg [31:0] noise_custom[0:G18_IMG_PIXELS-1];
    reg [7:0] received;
    reg [31:0] word_value,frame_golden;
    reg [31:0] result_words[0:6];
    integer i,j,k,frame_writes=0,frame_count=0,active_mode=0;
    integer clocks=0;
    g18_soc dut(.clk(clk),.rst_n(rst_n),.uart_rx(uart_rx),.uart_tx(uart_tx),.soc_led(soc_led));
    task send_byte;
        input [7:0] data;
        integer bit_index;
        begin
            @(negedge clk);uart_rx=0;repeat(217)@(negedge clk);
            for(bit_index=0;bit_index<8;bit_index=bit_index+1)begin
                uart_rx=data[bit_index];repeat(217)@(negedge clk);
            end
            uart_rx=1;repeat(217)@(negedge clk);
        end
    endtask
    task receive_byte;
        output [7:0] data;
        integer bit_index,elapsed;
        begin
            elapsed=0;
            while(uart_tx!==1'b0 && elapsed<30000000)begin @(negedge clk);elapsed=elapsed+1;end
            if(elapsed==30000000)begin check("serial response timeout",0,check_constants[1]);finish_checks;end
            repeat(108)@(negedge clk);
            check("UART response start bit",uart_tx,c[0]);
            for(bit_index=0;bit_index<8;bit_index=bit_index+1)begin
                repeat(217)@(negedge clk);data[bit_index]=uart_tx;
            end
            repeat(217)@(negedge clk);check("UART response stop bit",uart_tx,c[1]);
            repeat(109)@(negedge clk);
        end
    endtask
    always @(posedge clk)begin
        if(rst_n)begin
            clocks=clocks+1;
            if(dut.cpu_halted)begin
                $display("CPU fault=%0d PC=%h instruction=%h",dut.cpu_fault_code,dut.cpu_fault_pc,dut.cpu.e_instr);
                check("CPU remains running",dut.cpu_halted,c[0]);finish_checks;
            end
            if(dut.fabric.acc_start)begin
                status_reads=0;watch_driver=1;launch_clock=clocks;
            end
            if(watch_driver && dut.fabric.accel_req && !dut.fabric.slv_we) begin
                if(dut.fabric.slv_addr[7:0]==8'h04) status_reads=status_reads+1;
                if(dut.fabric.slv_addr[7:0]==8'h14) begin
                    $display("DRIVER mode=%0d status_reads=%0d launch_to_cycles_read=%0d",active_mode,status_reads,clocks-launch_clock);
                    watch_driver=0;
                end
            end
            if(dut.fabric.acc_start)begin frame_writes=0;active_mode=dut.fabric.cfg_mode;end
            if(dut.fabric.out_px_en && dut.fabric.out_px_we)begin
                case(active_mode)
                    0:frame_golden=stored_g[frame_writes];
                    1:frame_golden=stored_s[frame_writes];
                    2:frame_golden=stored_e[frame_writes];
                    default:frame_golden=noise_custom[frame_writes];
                endcase
                $sformat(check_name,"C-started frame %0d pixel %0d",frame_count,frame_writes);
                check(check_name,dut.fabric.out_px_wdata,frame_golden);
                frame_writes=frame_writes+1;
            end
            if(dut.fabric.acc_done)begin
                check("C-started full-frame write count",frame_writes,c[17]);
                frame_count=frame_count+1;
            end
        end
    end
    initial begin
        if($test$plusargs("VCD"))begin $dumpfile("tb_system.vcd");$dumpvars(0,tb_system);end
        $readmemh("firmware/driver_timing_addr.mem",timing_address);
        $readmemh("sim/golden/controls.mem",c);
        $readmemh("sim/golden/boot.mem",boot);$readmemh("sim/golden/ping.mem",ping);
        $readmemh("sim/golden/startup.mem",startup);$readmemh("sim/golden/startup_bytes.mem",startup_bytes);
        $readmemh("sim/golden/tag_tests.mem",test_tag);$readmemh("sim/golden/tag_result.mem",run_tag);
        $readmemh("sim/golden/tag_upload.mem",upload_tag);$readmemh("sim/golden/tag_coeff.mem",coeff_tag);
        $readmemh("sim/golden/tag_error.mem",error_tag);$readmemh("sim/golden/error_unknown.mem",error_unknown);
        $readmemh("sim/golden/error_config.mem",error_config);
        $readmemh("sim/golden/stored_gauss_out.mem",stored_g);
        $readmemh("sim/golden/stored_sharp_out.mem",stored_s);
        $readmemh("sim/golden/stored_sobel_out.mem",stored_e);
        $readmemh("sim/golden/noise_in.mem",source);
        $readmemh("sim/golden/noise_custom_out.mem",noise_custom);
        $readmemh("sim/golden/custom_coefficients.mem",coeff);
        $readmemh("sim/golden/frame_cycles.mem",frame_cycles);
        repeat(5)@(negedge clk);rst_n=1;
        for(i=0;i<4;i=i+1)begin receive_byte(received);check("boot banner",received,boot[i]);end
        $display("MEASURE: boot completed after %0d system clocks at 25 MHz",clocks);
        check("firmware ready LED",soc_led[2],c[1]);check("three startup frames completed",frame_count,c[3]);
        for(i=0;i<6;i=i+1)check("startup scratch result",dut.fabric.scratch.words[i+1],startup[i]);
        for(i=0;i<G18_IMG_PIXELS;i=i+1)begin
            check("startup C Sobel image",(dut.fabric.software_image.memory[i/4]>>((i%4)*8))&255,stored_e[i]);
            check("startup hardware Sobel image",(dut.fabric.output_image.memory[i/4]>>((i%4)*8))&255,stored_e[i]);
        end
        send_byte("P");for(i=0;i<4;i=i+1)begin receive_byte(received);check("ping reply",received,ping[i]);end
        send_byte("T");for(i=0;i<4;i=i+1)begin receive_byte(received);check("TST1 tag",received,test_tag[i]);end
        for(i=0;i<24;i=i+1)begin receive_byte(received);check("C workload and M results",received,startup_bytes[i]);end
        send_byte("?");for(i=0;i<4;i=i+1)begin receive_byte(received);check("unknown command tag",received,error_tag[i]);end
        for(i=0;i<4;i=i+1)begin receive_byte(received);check("unknown command code",received,error_unknown[i]);end
        send_byte("R");send_byte(4);send_byte(0);send_byte(0);send_byte(0);
        for(i=0;i<4;i=i+1)begin receive_byte(received);check("invalid config tag",received,error_tag[i]);end
        for(i=0;i<4;i=i+1)begin receive_byte(received);check("invalid config code",received,error_config[i]);end
        // Upload a different supplied input through actual UART and C stores.
        transfer_begin=clocks;
        send_byte("U");for(i=0;i<G18_IMG_PIXELS;i=i+1)send_byte(source[i]);
        for(i=0;i<4;i=i+1)begin receive_byte(received);check("upload acknowledgement",received,upload_tag[i]);end
        upload_done=clocks;
        for(i=0;i<G18_IMG_PIXELS;i=i+1)check("uploaded image BRAM byte",(dut.fabric.input_image.memory[i/4]>>((i%4)*8))&255,source[i]);
        send_byte("F");for(i=0;i<9;i=i+1)send_byte(coeff[i]);
        for(i=0;i<4;i=i+1)begin receive_byte(received);check("signed kernel acknowledgement",received,coeff_tag[i]);end
        run_begin=clocks;
        send_byte("R");send_byte(3);send_byte(3);send_byte(128);send_byte(0);
        for(i=0;i<4;i=i+1)begin receive_byte(received);check("result header tag",received,run_tag[i]);end
        for(i=0;i<7;i=i+1)begin
            word_value=0;
            for(j=0;j<4;j=j+1)begin receive_byte(received);word_value=word_value|({24'd0,received}<<(8*j));end
            result_words[i]=word_value;
            case(i)
                0:check("result mode",word_value,c[3]);
                1:check("result threshold",word_value,c[8]);
                2:check("result shift",word_value,c[3]);
                3:check("software cycle measurement nonzero",word_value!=0,c[1]);
                4:check("accelerator exact frame cycles",word_value,frame_cycles[0]);
                5:check("path cycle measurement nonzero",word_value!=0,c[1]);
                6:check("software/hardware mismatch count",word_value,c[0]);
            endcase
        end
        $display("MEASURE: custom software=%0d cycles, accelerator=%0d cycles, accelerator path=%0d cycles, mismatches=%0d", result_words[3],result_words[4],result_words[5],result_words[6]);
        timing_index=(timing_address[0]-32'h10000)/4;
        check("driver stored hardware duration",dut.fabric.data_memory.memory[timing_index],frame_cycles[0]);
        check("driver poll accounting",dut.fabric.data_memory.memory[timing_index+3]>0,1);
        check("blocking wait duration nonzero",dut.fabric.data_memory.memory[timing_index+4]>0,1);
        $display("BLOCKING hardware=%0d path=%0d check=%0d polls=%0d wait=%0d",dut.fabric.data_memory.memory[timing_index],
            dut.fabric.data_memory.memory[timing_index+1],dut.fabric.data_memory.memory[timing_index+2],
            dut.fabric.data_memory.memory[timing_index+3],dut.fabric.data_memory.memory[timing_index+4]);
        for(k=0;k<2;k=k+1)begin
            for(i=0;i<G18_IMG_PIXELS;i=i+1)begin
                receive_byte(received);$sformat(check_name,"download image %0d pixel %0d",k,i);
                check(check_name,received,noise_custom[i]);
            end
        end
        $display("TRANSFER upload_roundtrip=%0d run_roundtrip=%0d upload_through_final_download=%0d cycles_at_25MHz",upload_done-transfer_begin,clocks-run_begin,clocks-transfer_begin);
        check("four real CPU-started frames",frame_count,c[4]);
        check("no receive overflow",soc_led[3],c[0]);
        finish_checks;
    end
    // Allow 40 simulated seconds at 25 MHz for boot and the full UART exchange.
    // Avoid #40000000000: XSim can truncate that unsized delay to 32 bits,
    // firing after 1,345,294,336 ns, during the 256x256 image upload.
    // The repeat count fits in a signed 32-bit integer; each cycle is 40 ns.
    initial begin
        repeat (1000000000) @(negedge clk);
        $display("WATCHDOG: 40-second budget expired; clocks=%0d frames=%0d pixel_index=%0d",
                 clocks,frame_count,i);
        check("system global timeout",0,check_constants[1]);
        finish_checks;
    end
endmodule
