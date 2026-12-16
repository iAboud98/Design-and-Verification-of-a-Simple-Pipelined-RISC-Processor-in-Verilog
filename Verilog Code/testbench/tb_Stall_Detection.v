// tb_Stall_Detection: self-checking test of load-use stall detection.
`timescale 1ns/1ps
`include "src/Stall_Detection.v"

module tb_Stall_Detection;
    reg  MEMRead_EX, SecondCycle;
    reg  [1:0] Ra_Needed, Rb_Needed;
    reg  [3:0] Rd_EX, Ra, Rb;
    wire stall;
    integer errors = 0;

    Stall_Detection uut (.MEMRead_EX(MEMRead_EX), .SecondCycle(SecondCycle),
                         .Ra_Needed(Ra_Needed), .Rb_Needed(Rb_Needed),
                         .Rd_EX(Rd_EX), .Ra(Ra), .Rb(Rb), .stall(stall));

    task check(input mr, input sc, input [3:0] ex, input [3:0] a, input [3:0] b,
               input [1:0] an, input [1:0] bn, input exp);
        begin
            MEMRead_EX = mr; SecondCycle = sc; Rd_EX = ex; Ra = a; Rb = b;
            Ra_Needed = an; Rb_Needed = bn; #1;
            if (stall !== exp) begin
                errors = errors + 1;
                $display("FAIL: MR=%b 2nd=%b RdEX=%0d Ra=%0d Rb=%0d -> stall=%b", mr, sc, ex, a, b, stall);
            end
        end
    endtask

    initial begin
        check(0, 0, 3, 3, 5, 2'b11, 2'b11, 0);   // not a load
        check(1, 0, 3, 3, 5, 2'b11, 2'b00, 1);   // hazard on Ra
        check(1, 0, 5, 2, 5, 2'b00, 2'b11, 1);   // hazard on Rb
        check(1, 0, 5, 5, 2, 2'b00, 2'b11, 0);   // Ra matches but not needed
        check(1, 1, 5, 2, 5, 2'b00, 2'b11, 0);   // LDW/SDW second cycle
        check(1, 0, 7, 2, 3, 2'b11, 2'b11, 0);   // no match
        if (errors == 0) $display("tb_Stall_Detection: PASS");
        else             $display("tb_Stall_Detection: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
