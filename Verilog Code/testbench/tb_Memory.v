// tb_Memory: self-checking test of the data memory (preload, write, read, OE).
`timescale 1ns/1ps
`include "src/Memory.v"

module tb_Memory;
    reg  clk = 0, MemW = 0, MemR = 0;
    reg  [15:0] address = 0;
    reg  [31:0] Data_in = 0;
    wire [31:0] Data_out;
    integer errors = 0;

    Memory uut (.clk(clk), .MemW(MemW), .MemR(MemR), .address(address),
                .Data_in(Data_in), .Data_out(Data_out));

    always #5 clk = ~clk;

    task read_check(input [15:0] a, input [31:0] exp);
        begin
            MemR = 1; address = a; #1;
            if (Data_out !== exp) begin
                errors = errors + 1;
                $display("FAIL: Mem[%0d]=%h (expected %h)", a, Data_out, exp);
            end
            MemR = 0;
        end
    endtask

    initial begin
        read_check(0, 32'h00000001);                 // from data/DataFile.dat
        read_check(5, 32'hDEADBEEF);
        read_check(100, 32'h00000000);                // zero filled
        @(negedge clk) MemW = 1; address = 17; Data_in = 32'hCAFEBABE;
        @(negedge clk) MemW = 0;
        read_check(17, 32'hCAFEBABE);
        #1 if (Data_out !== 32'bz) begin errors = errors + 1; $display("FAIL: output should float when MemR=0"); end
        if (errors == 0) $display("tb_Memory: PASS");
        else             $display("tb_Memory: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
