`include "../src/PC_Control.v"
`timescale 1ns / 1ps

module tb_PC_Control;

    reg  [15:0] PC, Rs, Ext_Imm;
    reg  [5:0] OP;
    reg        Zero, Less, Greater, Delay, LDWSDW;
    wire [15:0] NextPC;
    wire [15:0] ReturnAddress;

    PC_Control uut(
        .PC(PC),
        .Rs(Rs),
        .Ext_Imm(Ext_Imm),
        .OP(OP),
        .Zero(Zero),
        .Less(Less),
        .Greater(Greater),
        .Delay(Delay),
        .LDWSDW(LDWSDW),
        .NextPC(NextPC),
        .ReturnAddress(ReturnAddress)
    );

    integer i;

    initial begin

        $display("Testing PC_Control Module");
        PC = 16'd100;
        Rs = 16'd250;
        Ext_Imm = 16'd5;

        for (i = 0; i <= 7; i++) begin
            OP = i;
            #10;
            $display("OP=%0d -> NextPC = %0d (Expected: 101)", OP, NextPC);
        end

        OP = 8; Delay = 1; LDWSDW = 1; #10;
        $display("LDW stall -> NextPC = %0d (Expected: 100)", NextPC);
        Delay = 0; #10;
        $display("LDW continue -> NextPC = %0d (Expected: 101)", NextPC);

        OP = 9; Delay = 1; LDWSDW = 1; #10;
        $display("SDW stall -> NextPC = %0d (Expected: 100)", NextPC);
        Delay = 0; #10;
        $display("SDW continue -> NextPC = %0d (Expected: 101)", NextPC);

        // BZ
        OP = 10; Zero = 1; Ext_Imm = 4; #10;
        $display("BZ taken -> NextPC = %0d (Expected: 100+4-1=103)", NextPC);
        Zero = 0; #10;
        $display("BZ not taken -> NextPC = %0d (Expected: 101)", NextPC);

        // BGZ
        OP = 11; Greater = 1; Ext_Imm = 6; #10;
        $display("BGZ taken -> NextPC = %0d (Expected: 105)", NextPC);
        Greater = 0; #10;
        $display("BGZ not taken -> NextPC = %0d (Expected: 101)", NextPC);

        // BLZ
        OP = 12; Less = 1; Ext_Imm = 3; #10;
        $display("BLZ taken -> NextPC = %0d (Expected: 102)", NextPC);
        Less = 0; #10;
        $display("BLZ not taken -> NextPC = %0d (Expected: 101)", NextPC);

        // JR
        OP = 13; Rs = 16'd77; #10;
        $display("JR -> NextPC = %0d (Expected: 77)", NextPC);

        // J
        OP = 14; Ext_Imm = 7; #10;
        $display("J -> NextPC = %0d (Expected: 100+7-1=106)", NextPC);

        // CALL
        OP = 15; Ext_Imm = 7; #10;
        $display("CALL -> NextPC = %0d (Expected: 100+7-1=106)", NextPC);

        $finish;
    end

endmodule
