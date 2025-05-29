`include "../src/ALU_Comparator.v"

`timescale 1ns / 1ps

module tb_ALU_Comparator;

    reg [31:0] ALU_A, ALU_B;
    wire eq, gt, lt;

    ALU_Comparator uut (
        .ALU_A(ALU_A),
        .ALU_B(ALU_B),
        .eq(eq),
        .gt(gt),
        .lt(lt)
    );

    initial begin
        $display("Time | ALU_A       ALU_B       | eq gt lt");
        $monitor("%4t | %10d %10d |  %b  %b  %b", 
                 $time, ALU_A, ALU_B, eq, gt, lt);

        // Equal test
        ALU_A = 32'd100;
        ALU_B = 32'd100;
        #10;

        // Greater than test
        ALU_A = 32'd200;
        ALU_B = 32'd100;
        #10;

        // Less than test
        ALU_A = 32'd50;
        ALU_B = 32'd150;
        #10;

        // Another equal test with zero
        ALU_A = 32'd0;
        ALU_B = 32'd0;
        #10;

        // Negative vs positive
        ALU_A = -32'd1;
        ALU_B = 32'd1;
        #10;

        // Positive vs negative
        ALU_A = 32'd1;
        ALU_B = -32'd1;
        #10;

        $finish;
    end

endmodule
