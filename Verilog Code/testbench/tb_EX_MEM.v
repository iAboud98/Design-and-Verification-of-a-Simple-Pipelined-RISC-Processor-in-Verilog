`timescale 1ns / 1ps
`include "../src/EX_MEM.v"

module tb_EX_MEM;

    reg clk;
    reg RegW_EX, MemWrite_EX, MemRead_EX;
    reg [1:0] WBdata_EX;
    reg [3:0] Rd_EX;
    reg [31:0] ReturnAddress_EX, BusB_EX, Result_EX;

    wire [31:0] ReturnAddress_Mem, BusB_Mem, Result_Mem;
    wire [2:0] Rd_MEM;
    wire [1:0] WBdata_Mem;
    wire RegW_Mem, MemWrite_Mem, MemRead_Mem;

    EX_MEM uut (
        .clk(clk),
        .RegW_EX(RegW_EX),
        .MemWrite_EX(MemWrite_EX),
        .MemRead_EX(MemRead_EX),
        .WBdata_EX(WBdata_EX),
        .Rd_EX(Rd_EX),
        .ReturnAddress_EX(ReturnAddress_EX),
        .BusB_EX(BusB_EX),
        .Result_EX(Result_EX),
        .ReturnAddress_Mem(ReturnAddress_Mem),
        .BusB_Mem(BusB_Mem),
        .Result_Mem(Result_Mem),
        .Rd_MEM(Rd_MEM),
        .WBdata_Mem(WBdata_Mem),
        .RegW_Mem(RegW_Mem),
        .MemWrite_Mem(MemWrite_Mem),
        .MemRead_Mem(MemRead_Mem)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        RegW_EX = 1;
        MemWrite_EX = 0;
        MemRead_EX = 1;
        WBdata_EX = 2'b10;
        Rd_EX = 4'b1010;
        ReturnAddress_EX = 32'hDEADBEEF;
        BusB_EX = 32'hCAFEBABE;
        Result_EX = 32'h12345678;

        #10; 

        $display("ReturnAddress_Mem = %h (Expected: DEADBEEF)", ReturnAddress_Mem);
        $display("BusB_Mem = %h (Expected: CAFEBABE)", BusB_Mem);
        $display("Result_Mem = %h (Expected: 12345678)", Result_Mem);
        $display("Rd_MEM = %b (Expected: 010)", Rd_MEM); 
        $display("WBdata_Mem = %b (Expected: 10)", WBdata_Mem);
        $display("RegW_Mem = %b (Expected: 1)", RegW_Mem);
        $display("MemWrite_Mem = %b (Expected: 0)", MemWrite_Mem);
        $display("MemRead_Mem = %b (Expected: 1)", MemRead_Mem);

        #10;
        $finish;
    end

endmodule