// [INTEGRATION CHANGE] New readmemh retirement checker | reuse architectural golden traces while retaining a clearly labelled external memory environment | original: standalone text-scanned CPU bench
`timescale 1ns/1ps
module tb_cpu;
    `include "check.vh"
    reg clk=0;always #20 clk=~clk;
    reg rst_n=0;
    wire ibus_req,dbus_req,dbus_we,dbus_ready,dbus_err;
    wire [31:0] ibus_addr,ibus_rdata,dbus_addr,dbus_wdata,dbus_rdata;
    wire [3:0] dbus_be;
    wire cpu_halted,cpu_retire,cpu_stall,retire_rd_write;
    wire [3:0] cpu_fault_code;
    wire [4:0] retire_rd;
    wire [31:0] cpu_fault_pc,retire_pc,retire_instr,retire_rd_data;
    reg [8*80-1:0] program_name;
    reg [8*180-1:0] file_name;
    reg [31:0] ending[0:2];
    reg [31:0] trace_words[0:199999];
    reg [31:0] expected_memory[0:16383];
    integer retired=0,wait_clocks=0,waited=0,cycles=0,i,status;
    wire in_ram=(dbus_addr>=32'h10000 && dbus_addr<32'h20000);
    assign dbus_ready=waited>=wait_clocks;
    assign dbus_err=!in_ram;
    // Verification-only 64 KiB external environment matches the ORIGINAL CPU
    // architectural golden programs; production SoC DMEM remains 32 KiB.
    always @(posedge clk)begin
        if(!rst_n || !dbus_req || dbus_ready)waited<=0;
        else waited<=waited+1;
    end
    rv32im_core dut(.clk(clk),.rst_n(rst_n),.ibus_req(ibus_req),.ibus_addr(ibus_addr),.ibus_rdata(ibus_rdata),
        .dbus_req(dbus_req),.dbus_we(dbus_we),.dbus_addr(dbus_addr),.dbus_be(dbus_be),.dbus_wdata(dbus_wdata),
        .dbus_ready(dbus_ready),.dbus_err(dbus_err),.dbus_rdata(dbus_rdata),.cpu_halted(cpu_halted),
        .cpu_fault_code(cpu_fault_code),.cpu_fault_pc(cpu_fault_pc),.cpu_retire(cpu_retire),.cpu_stall(cpu_stall),
        .retire_pc(retire_pc),.retire_instr(retire_instr),.retire_rd_write(retire_rd_write),
        .retire_rd(retire_rd),.retire_rd_data(retire_rd_data));
    word_ram #(.WORDS(8192)) instruction_memory(.clk(clk),.s_req(ibus_req),.s_we(1'b0),
        .s_addr(ibus_addr[14:0]),.s_be(4'hf),.s_wdata(32'd0),.s_ready(),.s_rdata(ibus_rdata));
    word_ram #(.WORDS(16384)) data_memory(.clk(clk),.s_req(dbus_req && dbus_ready && in_ram),
        .s_we(dbus_we),.s_addr(dbus_addr[15:0]),.s_be(dbus_be),.s_wdata(dbus_wdata),.s_ready(),.s_rdata(dbus_rdata));
    always @(posedge clk)begin
        if(rst_n && cpu_retire)begin
            if(retired>=ending[2])begin check("unexpected extra retired instruction",1,check_constants[0]);finish_checks;end
            $sformat(check_name,"%0s trace %0d PC",program_name,retired);
            check(check_name,retire_pc,trace_words[retired*5]);
            check("retired instruction",retire_instr,trace_words[retired*5+1]);
            check("register write enable",retire_rd_write,trace_words[retired*5+2]);
            if(retire_rd_write)begin
                check("destination register",retire_rd,trace_words[retired*5+3]);
                check("architectural register value",retire_rd_data,trace_words[retired*5+4]);
            end
            retired=retired+1;
        end
    end
    initial begin
        if($test$plusargs("VCD"))begin $dumpfile("tb_cpu.vcd");$dumpvars(0,tb_cpu);end
        program_name="arith";
        status=$value$plusargs("PROG=%s",program_name);
        status=$value$plusargs("WAIT=%d",wait_clocks);
        $sformat(file_name,"sim/golden/cpu_%0s_end.mem",program_name);$readmemh(file_name,ending);
        if(ending[2]>40000)begin check("trace fits checker",0,check_constants[1]);finish_checks;end
        $sformat(file_name,"sim/golden/cpu_%0s_trace.mem",program_name);
        if(ending[2]!=0)$readmemh(file_name,trace_words,0,ending[2]*5-1);
        $sformat(file_name,"sim/golden/cpu_%0s_data.mem",program_name);$readmemh(file_name,expected_memory);
        #1;
        $sformat(file_name,"sim/golden/cpu_%0s.mem",program_name);$readmemh(file_name,instruction_memory.memory);
        repeat(4)@(negedge clk);rst_n=1;
        while(!cpu_halted && cycles<300000)begin @(negedge clk);cycles=cycles+1;end
        repeat(10)@(negedge clk);
        check("CPU halted by expected terminating fault",cpu_halted,check_constants[1]);
        check("precise fault code",cpu_fault_code,ending[0]);check("precise fault PC",cpu_fault_pc,ending[1]);
        check("retirement count",retired,ending[2]);
        for(i=0;i<16384;i=i+1)begin
            $sformat(check_name,"final external RAM word %0d",i);
            check(check_name,data_memory.memory[i],expected_memory[i]);
        end
        finish_checks;
    end
endmodule
