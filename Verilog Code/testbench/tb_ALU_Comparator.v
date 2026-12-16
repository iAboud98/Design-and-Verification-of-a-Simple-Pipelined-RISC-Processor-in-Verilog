// tb_ALU_Comparator: self-checking test of the signed decode-stage comparator.
`timescale 1ns/1ps
`include "src/ALU_Comparator.v"

module tb_ALU_Comparator;
    reg  [31:0] A, B;
    wire eq, gt, lt;
    integer errors = 0;

    ALU_Comparator uut (.ALU_A(A), .ALU_B(B), .eq(eq), .gt(gt), .lt(lt));

    task check(input [31:0] a, input [31:0] b, input e, input g, input l);
        begin
            A = a; B = b; #1;
            if ({eq, gt, lt} !== {e, g, l}) begin
                errors = errors + 1;
                $display("FAIL: A=%h B=%h -> eq=%b gt=%b lt=%b", a, b, eq, gt, lt);
            end
        end
    endtask

    initial begin
        check(32'd0,        32'd0, 1, 0, 0);
        check(32'd5,        32'd0, 0, 1, 0);
        check(32'hFFFFFFFB, 32'd0, 0, 0, 1);   // -5 < 0
        check(32'h80000000, 32'd1, 0, 0, 1);   // most negative
        if (errors == 0) $display("tb_ALU_Comparator: PASS");
        else             $display("tb_ALU_Comparator: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
