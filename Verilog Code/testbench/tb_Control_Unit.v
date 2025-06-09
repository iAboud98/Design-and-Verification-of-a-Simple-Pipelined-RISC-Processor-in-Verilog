`include "../src/Control_Unit.v"
`timescale 1ns/1ps
module tb_Control_Unit;

    reg clk = 0;
    reg reset = 0;
    reg [5:0] OP;
    reg Error;
    reg stall;  

    wire RegWrite, MemRead, MemWrite, RegSrc, ExtOp, LDWSDW, secondCycle;
    wire [1:0] ALUSrc, WBdata, ALUop, counterData, RA_needed, RB_needed;
    wire clear, count;

    Control_Unit uut (
        .clk(clk),
        .reset(reset),
        .OP(OP),
        .Error(Error),
        .stall(stall),  
        .RegWrite(RegWrite),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .ALUSrc(ALUSrc),
        .RegSrc(RegSrc),
        .WBdata(WBdata),
        .ALUop(ALUop),
        .ExtOp(ExtOp),
        .clear(clear),
        .count(count),
		.delay(delay),
        .counterData(counterData),
        .LDWSDW(LDWSDW),
        .secondCycle(secondCycle),
        .RA_needed(RA_needed),
        .RB_needed(RB_needed)
    );

    always #5 clk = ~clk;

    task show_state;
        $display("OP=%0d | RW=%b MR=%b MW=%b AS=%b RS=%b WB=%b ALU=%b ExtOp=%b | stall=%b count=%b clear=%b | LDWSDW=%b second=%b CD=%d delay=%d | RA=%b RB=%b",
            OP, RegWrite, MemRead, MemWrite, ALUSrc, RegSrc, WBdata, ALUop, ExtOp,
            stall, count, clear, LDWSDW, secondCycle, counterData, delay, RA_needed, RB_needed);
    endtask

    integer i, j, k, r;

    initial begin
        $display("------ Testing control_unit ------");

        reset = 1; #10; reset = 0;
        stall = 0;
        Error = 0;

        for (i = 0; i <= 15; i++) begin
            OP = i;
            reset = 1; #10; reset = 0;
            show_state();
        end

        OP = 6'd8;
        stall = 0;
        Error = 0;
        $display("\n------ Testing LDW multicycle (stall=0) ------");
        for (j = 0; j < 6; j++) begin
            #10;
            show_state();
        end

        OP = 6'd9;
        stall = 0;
        $display("\n------ Testing SDW multicycle (stall=0) ------");
        for (k = 0; k < 6; k++) begin
            #10;
            show_state();
        end

        OP = 6'd8;
        stall = 1; 
        $display("\n------ Testing LDW with stall=1 (should freeze counter) ------");
        for (r = 0; r < 4; r++) begin
            #10;
            show_state();
        end

        OP = 6'd8;
        stall = 0;
        Error = 1;
        $display("\n------ Testing LDW with Error=1 ------");
        #10; show_state();

        reset = 1; #10; reset = 0;
        $display("\n------ After Reset ------");
        #10; show_state();

        $display("------ Done ------");
        $finish;
    end

endmodule

