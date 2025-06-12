`timescale 1ns/1ps
`include "../src/RegistersFile.v"

module tb_RegistersFile;

    reg  [3:0] RA, RB, RW;
    reg        RegWrite;
    reg        clk;
    reg  [31:0] BusW;
    wire [31:0] BusA, BusB;

    RegistersFile uut (
        .RA(RA),
        .RB(RB),
        .RW(RW),
        .RegWrite(RegWrite),
        .clk(clk),
        .BusW(BusW),
        .BusA(BusA),
        .BusB(BusB)
    );


    always #5 clk = ~clk; 

    initial begin
    clk = 0;

    RA = 4'b0000; // Register A address
    RB = 4'b0001; // Register B address

    $display("BusA = %h, BusB = %h", BusA, BusB); // Should print 12345678
    $finish;
end


endmodule
