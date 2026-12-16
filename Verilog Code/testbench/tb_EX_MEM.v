// tb_EX_MEM: self-checking test of the EX/MEM register.
`timescale 1ns/1ps
`include "src/EX_MEM.v"

module tb_EX_MEM;
    reg  clk = 0, reset = 1;
    reg  RegW = 0, MemW = 0, MemR = 0;
    reg  [1:0]  WB = 0;
    reg  [3:0]  Rd = 0;
    reg  [31:0] RA = 0, BusB = 0, Res = 0;
    wire [31:0] RA_o, BusB_o, Res_o;
    wire [3:0]  Rd_o;
    wire [1:0]  WB_o;
    wire RegW_o, MemW_o, MemR_o;
    integer errors = 0;

    EX_MEM uut (.clk(clk), .reset(reset), .RegW_EX(RegW), .MemWrite_EX(MemW), .MemRead_EX(MemR),
                .WBdata_EX(WB), .Rd_EX(Rd), .ReturnAddress_EX(RA), .BusB_EX(BusB), .Result_EX(Res),
                .ReturnAddress_Mem(RA_o), .BusB_Mem(BusB_o), .Result_Mem(Res_o), .Rd_MEM(Rd_o),
                .WBdata_Mem(WB_o), .RegW_Mem(RegW_o), .MemWrite_Mem(MemW_o), .MemRead_Mem(MemR_o));

    always #5 clk = ~clk;

    initial begin
        #7 if (Res_o !== 0 || RegW_o !== 0) begin errors = errors + 1; $display("FAIL: reset"); end
        #5 reset = 0;
        RegW = 1; MemW = 0; MemR = 1; WB = 2'b10; Rd = 9; RA = 7; BusB = 32'hCAFE; Res = 32'h1234;
        @(posedge clk); #1;
        if ({RegW_o, MemW_o, MemR_o, WB_o, Rd_o} !== {1'b1, 1'b0, 1'b1, 2'b10, 4'd9} ||
            RA_o !== 7 || BusB_o !== 32'hCAFE || Res_o !== 32'h1234) begin
            errors = errors + 1; $display("FAIL: values not latched");
        end
        if (errors == 0) $display("tb_EX_MEM: PASS");
        else             $display("tb_EX_MEM: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
