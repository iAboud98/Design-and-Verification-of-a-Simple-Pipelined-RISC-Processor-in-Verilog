// tb_ALU: self-checking test of the ALU (OR, ADD, SUB, CMP).
`timescale 1ns/1ps
`include "src/ALU.v"

module tb_ALU;
    reg  [31:0] A, B;
    reg  [1:0]  ALUop;
    wire [31:0] OUT;
    wire Z, LT, GT;
    integer errors = 0;

    ALU uut (.A(A), .B(B), .ALUop(ALUop), .OUT(OUT), .Z(Z), .LT(LT), .GT(GT));

    task check(input [31:0] a, input [31:0] b, input [1:0] op, input [31:0] exp);
        begin
            A = a; B = b; ALUop = op; #1;
            if (OUT !== exp) begin
                errors = errors + 1;
                $display("FAIL: op=%b A=%h B=%h -> %h (expected %h)", op, a, b, OUT, exp);
            end
        end
    endtask

    initial begin
        check(32'hF0F0_0000, 32'h0000_0F0F, 2'b00, 32'hF0F0_0F0F);  // OR
        check(32'd7,         32'd5,         2'b01, 32'd12);         // ADD
        check(32'd5,         32'hFFFFFFFD,  2'b01, 32'd2);          // ADD negative
        check(32'd5,         32'd7,         2'b10, 32'hFFFFFFFE);   // SUB
        check(32'd9,         32'd9,         2'b11, 32'd0);          // CMP equal
        check(32'hFFFFFFFF,  32'd1,         2'b11, 32'hFFFFFFFF);   // CMP -1 < 1 (signed)
        check(32'd3,         32'hFFFFFFF0,  2'b11, 32'd1);          // CMP 3 > -16
        if (errors == 0) $display("tb_ALU: PASS");
        else             $display("tb_ALU: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
