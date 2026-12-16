// tb_MEM_WB: self-checking test of the MEM/WB register.
`timescale 1ns/1ps
`include "src/MEM_WB.v"

module tb_MEM_WB;
    reg  clk = 0, reset = 1, RegW = 0;
    reg  [3:0]  Rd = 0;
    reg  [31:0] Data = 0;
    wire RegW_o;
    wire [3:0]  Rd_o;
    wire [31:0] Data_o;
    integer errors = 0;

    MEM_WB uut (.clk(clk), .reset(reset), .RegW_Mem(RegW), .Rd_Mem(Rd), .Data_Mem(Data),
                .RegW_WB(RegW_o), .Rd_WB(Rd_o), .Data_WB(Data_o));

    always #5 clk = ~clk;

    initial begin
        #12 reset = 0;
        RegW = 1; Rd = 14; Data = 32'h55AA55AA;
        @(posedge clk); #1;
        if (RegW_o !== 1 || Rd_o !== 14 || Data_o !== 32'h55AA55AA) begin
            errors = errors + 1; $display("FAIL: values not latched");
        end
        if (errors == 0) $display("tb_MEM_WB: PASS");
        else             $display("tb_MEM_WB: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
