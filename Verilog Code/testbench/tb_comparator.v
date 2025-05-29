`include "../src/comparator.v"

`timescale 1ns / 1ps

module tb_comparator;
    parameter N = 8;
    
    reg  [N-1:0] a, b;
    wire eq, gt, lt;

    comparator #(N) uut (
        .a(a),
        .b(b),
        .eq(eq),
        .gt(gt),
        .lt(lt)
    );

    initial begin
        $display("Time |  a  |  b  | EQ GT LT");
        a = 8'd10; b = 8'd10; #10;
        $display("%4t | %3d | %3d |  %b  %b  %b", $time, a, b, eq, gt, lt);

        a = 8'd25; b = 8'd17; #10;
        $display("%4t | %3d | %3d |  %b  %b  %b", $time, a, b, eq, gt, lt);

        a = 8'd5; b = 8'd9; #10;
        $display("%4t | %3d | %3d |  %b  %b  %b", $time, a, b, eq, gt, lt);

        $finish;
    end
endmodule
