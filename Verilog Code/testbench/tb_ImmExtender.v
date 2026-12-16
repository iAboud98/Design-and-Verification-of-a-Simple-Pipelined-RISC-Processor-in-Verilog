// tb_ImmExtender: self-checking test of zero / sign extension.
`timescale 1ns/1ps
`include "src/ImmExtender.v"

module tb_ImmExtender;
    reg  [13:0] Imm;
    reg         op;
    wire [31:0] ImmExt;
    integer errors = 0;

    ImmExtender uut (.Imm(Imm), .extension_op(op), .ImmExt(ImmExt));

    task check(input [13:0] i, input o, input [31:0] exp);
        begin
            Imm = i; op = o; #1;
            if (ImmExt !== exp) begin
                errors = errors + 1;
                $display("FAIL: Imm=%h op=%b -> %h (expected %h)", i, o, ImmExt, exp);
            end
        end
    endtask

    initial begin
        check(14'h0005, 1'b1, 32'h00000005);
        check(14'h3FFD, 1'b1, 32'hFFFFFFFD);   // -3 sign extended
        check(14'h3FFD, 1'b0, 32'h00003FFD);   // zero extended
        check(14'h2000, 1'b0, 32'h00002000);
        if (errors == 0) $display("tb_ImmExtender: PASS");
        else             $display("tb_ImmExtender: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
