// tb_RegistersFile: self-checking test of the register file (R0..R14 writable, R15 floats).
`timescale 1ns/1ps
`include "src/RegistersFile.v"

module tb_RegistersFile;
    reg  clk = 0, reset = 0, RegWrite = 0;
    reg  [3:0] RA = 0, RB = 0, RW = 0;
    reg  [31:0] BusW = 0;
    wire [31:0] BusA, BusB;
    integer errors = 0, i;

    RegistersFile uut (.clk(clk), .reset(reset), .RA(RA), .RB(RB), .RW(RW),
                       .RegWrite(RegWrite), .BusW(BusW), .BusA(BusA), .BusB(BusB));

    always #5 clk = ~clk;

    initial begin
        // write Rn = 0x100 + n for n = 0..14
        RegWrite = 1;
        for (i = 0; i < 15; i = i + 1) begin
            RW = i; BusW = 32'h100 + i; @(posedge clk); #1;
        end
        RW = 15; BusW = 32'hBAD; @(posedge clk); #1;      // ignored
        RW = 3;  BusW = 32'h999; RegWrite = 0; @(posedge clk); #1;  // RegWrite = 0: ignored

        for (i = 0; i < 15; i = i + 1) begin
            RA = i; RB = 14 - i; #1;
            if (BusA !== 32'h100 + i || BusB !== 32'h100 + 14 - i) begin
                errors = errors + 1;
                $display("FAIL: R%0d=%h R%0d=%h", i, BusA, 14 - i, BusB);
            end
        end
        RA = 15; #1;
        if (BusA !== 32'bz) begin errors = errors + 1; $display("FAIL: R15 should float, got %h", BusA); end

        reset = 1; #1; reset = 0; RA = 14; #1;
        if (BusA !== 0) begin errors = errors + 1; $display("FAIL: reset did not clear R14"); end

        if (errors == 0) $display("tb_RegistersFile: PASS");
        else             $display("tb_RegistersFile: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
