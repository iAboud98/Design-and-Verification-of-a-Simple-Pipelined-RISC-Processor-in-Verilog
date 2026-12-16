// tb_Control_Unit: self-checking test of the decoder (all 16 opcodes, Error
// gate) and of the LDW/SDW two-cycle sequencer (falling-edge counter).
`timescale 1ns/1ps
`include "src/Control_Unit.v"

module tb_Control_Unit;
    reg  clk = 0, reset = 1;
    reg  [5:0] OP = 0;
    reg  Error = 0, stall = 0;
    wire RegWrite, MemRead, MemWrite, RegSrc, ExtOp, delay, LDWSDW, secondCycle;
    wire [1:0] ALUSrc, WBdata, ALUop, RA_needed, RB_needed;
    integer errors = 0, i;

    Control_Unit uut (.clk(clk), .reset(reset), .OP(OP), .Error(Error), .stall(stall),
                      .RegWrite(RegWrite), .MemRead(MemRead), .MemWrite(MemWrite),
                      .ALUSrc(ALUSrc), .RegSrc(RegSrc), .WBdata(WBdata), .ALUop(ALUop),
                      .ExtOp(ExtOp), .delay(delay), .LDWSDW(LDWSDW), .secondCycle(secondCycle),
                      .RA_needed(RA_needed), .RB_needed(RB_needed));

    always #5 clk = ~clk;

    wire [10:0] word = {ExtOp, ALUop, WBdata, RegSrc, ALUSrc, MemWrite, MemRead, RegWrite};
    reg  [10:0] expected [0:15];

    task check_seq(input [8*28-1:0] name, input exp_second, input exp_delay);
        begin
            if (secondCycle !== exp_second || delay !== exp_delay) begin
                errors = errors + 1;
                $display("FAIL: %0s -> secondCycle=%b delay=%b", name, secondCycle, delay);
            end
        end
    endtask

    initial begin
        expected[0]  = 11'h041; expected[1]  = 11'h141; expected[2]  = 11'h241; expected[3]  = 11'h341;
        expected[4]  = 11'h049; expected[5]  = 11'h549; expected[6]  = 11'h50b; expected[7]  = 11'h52c;
        expected[8]  = 11'h50b; expected[9]  = 11'h52c; expected[10] = 11'h710; expected[11] = 11'h710;
        expected[12] = 11'h710; expected[13] = 11'h490; expected[14] = 11'h490; expected[15] = 11'h491;

        #12 reset = 0;

        // decoder
        for (i = 0; i < 16; i = i + 1) begin
            OP = i; #1;
            if (word !== expected[i]) begin
                errors = errors + 1;
                $display("FAIL: OP=%0d control word %h (expected %h)", i, word, expected[i]);
            end
        end
        OP = 63; #1;
        if (word !== 0) begin errors = errors + 1; $display("FAIL: NOP control word %h", word); end
        if (RB_needed !== 2'b11) begin errors = errors + 1; $display("FAIL: NOP RB_needed (signed compare)"); end
        OP = 12; #1;
        if (RB_needed !== 2'b00 || RA_needed !== 2'b11) begin errors = errors + 1; $display("FAIL: BLZ needed bits"); end
        OP = 15; #1;
        if (RA_needed !== 2'b00) begin errors = errors + 1; $display("FAIL: CLL RA_needed"); end

        // odd register LDW -> NOP
        OP = 8; Error = 1; #1;
        if (word !== 0 || LDWSDW !== 0) begin errors = errors + 1; $display("FAIL: LDW with Error not a NOP"); end
        Error = 0;

        // LDW sequencer: counter steps on falling edges
        @(posedge clk); OP = 0; #1;              // clear
        @(posedge clk); OP = 8; #1;
        check_seq("LDW enters decode", 0, 1);
        @(posedge clk); #1; check_seq("LDW first cycle", 0, 1);
        @(posedge clk); #1; check_seq("LDW second cycle", 1, 0);
        @(posedge clk); #1; check_seq("back-to-back LDW first", 0, 1);
        @(posedge clk); #1; check_seq("back-to-back LDW second", 1, 0);
        OP = 1; #1;         check_seq("async clear on non-LDW", 0, 0);

        // stall holds the counter at 1 (stays in the first cycle)
        @(posedge clk); OP = 9; #1;
        @(posedge clk); stall = 1; #1; check_seq("SDW first cycle, stall", 0, 1);
        @(posedge clk); #1;            check_seq("SDW held by stall", 0, 1);
        stall = 0;
        @(posedge clk); #1;            check_seq("SDW second cycle", 1, 0);

        if (errors == 0) $display("tb_Control_Unit: PASS");
        else             $display("tb_Control_Unit: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
