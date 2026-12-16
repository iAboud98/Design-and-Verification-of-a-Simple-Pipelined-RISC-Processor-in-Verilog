// tb_PC_Control: self-checking test of next-PC selection.
`timescale 1ns/1ps
`include "src/PC_Control.v"

module tb_PC_Control;
    reg  [31:0] PC, BusA, Ext_Imm;
    reg  [5:0]  OP;
    reg  Zero, Less, Greater, Delay, LDWSDW;
    wire [31:0] NextPC, ReturnAddress;
    integer errors = 0, i;

    PC_Control uut (.PC(PC), .BusA(BusA), .Ext_Imm(Ext_Imm), .OP(OP),
                    .Zero(Zero), .Less(Less), .Greater(Greater),
                    .Delay(Delay), .LDWSDW(LDWSDW),
                    .NextPC(NextPC), .ReturnAddress(ReturnAddress));

    task check(input [8*24-1:0] name, input [31:0] exp);
        begin
            #1;
            if (NextPC !== exp) begin
                errors = errors + 1;
                $display("FAIL: %0s -> NextPC=%0d (expected %0d)", name, NextPC, exp);
            end
        end
    endtask

    initial begin
        PC = 100; BusA = 250; Ext_Imm = 5;
        Zero = 0; Less = 0; Greater = 0; Delay = 0; LDWSDW = 0;

        for (i = 0; i <= 7; i = i + 1) begin OP = i; check("ALU / LW / SW", 101); end

        OP = 8;  Delay = 1; LDWSDW = 1; check("LDW first cycle", 100);
        Delay = 0;                      check("LDW second cycle", 101);
        OP = 9;  Delay = 1;             check("SDW first cycle", 100);
        Delay = 0; LDWSDW = 0;          check("SDW odd reg (NOP)", 101);

        OP = 10; Zero = 1; Ext_Imm = 4; check("BZ taken", 103);
        Zero = 0;                       check("BZ not taken", 101);
        OP = 11; Greater = 1; Ext_Imm = 6; check("BGZ taken", 105);
        Greater = 0;                    check("BGZ not taken", 101);
        OP = 12; Less = 1; Ext_Imm = 32'hFFFFFFFD; check("BLZ taken (back)", 96);
        Less = 0;                       check("BLZ not taken", 101);
        OP = 13; BusA = 77;             check("JR", 77);
        OP = 14; Ext_Imm = 7;           check("J", 106);
        OP = 15;                        check("CLL", 106);
        OP = 63;                        check("NOP (kill bubble)", 101);

        if (ReturnAddress !== PC) begin
            errors = errors + 1; $display("FAIL: ReturnAddress=%0d", ReturnAddress);
        end
        if (errors == 0) $display("tb_PC_Control: PASS");
        else             $display("tb_PC_Control: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
