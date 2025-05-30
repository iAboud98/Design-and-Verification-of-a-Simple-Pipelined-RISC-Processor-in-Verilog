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

    initial clk = 0;
    always #5 clk = ~clk; 

    initial begin
        $display("Time\tclk\tRegWrite\tRW\tBusW\t\tRA\tRB\tBusA\t\tBusB");
        $monitor("%4t\t%b\t%b\t\t%0d\t%h\t%0d\t%0d\t%h\t%h",
                 $time, clk, RegWrite, RW, BusW, RA, RB, BusA, BusB);

        RA = 0; RB = 0; RW = 0; RegWrite = 0; BusW = 0;

        #10;

        RW = 4'd3;
        BusW = 32'hDEADBEEF;
        RegWrite = 1;
        #10; 
        RegWrite = 0;

        #10;

        RA = 4'd3;
        RB = 4'd3;
        #10;

        RW = 4'd7;
        BusW = 32'hCAFEBABE;
        RegWrite = 1;
        #10;
        RegWrite = 0;

        #10;

        RA = 4'd7;
        RB = 4'd7;
        #10;

        $finish;
    end

endmodule
