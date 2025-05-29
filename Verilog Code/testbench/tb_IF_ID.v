`include "../src/IF_ID.v"

`timescale 1ns / 1ps

module tb_IF_ID;

    reg clk;
    reg Delay;
    reg [31:0] instruction_in;
    reg [31:0] NextPC_in;
    wire [31:0] instruction_out;
    wire [31:0] NextPC_out;

    // Instantiate the Unit Under Test (UUT)
    IF_ID uut (
        .clk(clk),
        .Delay(Delay),
        .instruction_in(instruction_in),
        .NextPC_in(NextPC_in),
        .instruction_out(instruction_out),
        .NextPC_out(NextPC_out)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        $display("Time\tDelay\tInstr_in\tNextPC_in\tInstr_out\tNextPC_out");

        clk = 0;
        Delay = 0;
        instruction_in = 32'h00000000;
        NextPC_in = 32'h00000000;

        #10;
        instruction_in = 32'h11111111;
        NextPC_in = 32'h00000004;

        #10;
        Delay = 1;  // stall the pipeline
        instruction_in = 32'h22222222;
        NextPC_in = 32'h00000008;

        #10;
        Delay = 0;  // resume pipeline
        instruction_in = 32'h33333333;
        NextPC_in = 32'h0000000C;

        #10;
        instruction_in = 32'h44444444;
        NextPC_in = 32'h00000010;

        #10;
        $finish;
    end

    always @(posedge clk) begin
        $display("%0t\t%b\t%h\t%h\t%h\t%h", $time, Delay, instruction_in, NextPC_in, instruction_out, NextPC_out);
    end

endmodule
