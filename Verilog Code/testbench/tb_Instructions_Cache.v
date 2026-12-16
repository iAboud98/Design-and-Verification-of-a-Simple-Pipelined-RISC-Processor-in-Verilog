// tb_Instructions_Cache: self-checking test that the instruction ROM loads data/Instructions.dat.
`timescale 1ns/1ps
`include "src/Instructions_Cache.v"

module tb_Instructions_Cache;
    reg  [15:0] address = 0;
    wire [31:0] inst;
    integer errors = 0;

    Instructions_Cache uut (.address(address), .inst(inst));

    task check(input [15:0] a, input [31:0] exp);
        begin
            address = a; #1;
            if (inst !== exp) begin
                errors = errors + 1;
                $display("FAIL: ROM[%0d]=%h (expected %h)", a, inst, exp);
            end
        end
    endtask

    initial begin
        check(0,  32'h18480000);
        check(1,  32'h04c48000);
        check(21, 32'h282c3ffd);
        check(22, 32'h00000000);
        if (errors == 0) $display("tb_Instructions_Cache: PASS");
        else             $display("tb_Instructions_Cache: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
