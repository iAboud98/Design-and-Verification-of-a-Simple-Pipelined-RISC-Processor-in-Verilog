`include "../src/ALU.v"

`timescale 1ns / 1ps

module tb_ALU;

    reg signed [31:0] A, B;
    reg signed [1:0] ALUop;
    wire signed [31:0] OUT;
    wire signed Z, GT, LT;
  
    // Instantiate the ALU module
    ALU test (
        .A(A),
        .B(B),
        .ALUop(ALUop),
        .OUT(OUT),
        .Z(Z),
        .GT(GT),
        .LT(LT)
    );

    initial begin
        A = 32'd4; B = 32'd2;
        $monitor("time = %0d, Input1 = %0d, Input2 = %0d, ALUop = %0d ===> OUT = %0d, Z = %b, GT = %b, LT = %b",
                 $time, A, B, ALUop, OUT, Z, GT, LT);
        #10; $display("OR"); ALUop = 0;
        #10; $display("ADD"); ALUop = 1;
        #10; $display("SUB"); ALUop = 2;
        #10; $display("CMP"); ALUop = 3;
        #10; 
        $finish;
    end

endmodule