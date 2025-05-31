`include "../src/ID_EX.v"
`timescale 1ns/1ps

module tb_ID_EX;

    reg clk = 0;
    always #5 clk = ~clk; 

    reg Stall;
    reg [31:0] ReturnAddress_in;
    reg [3:0] Rd_in;
    reg [1:0] WB_data_in;
    reg RegWrite_in;
    reg MemWrite_in;
    reg MemRead_in;
    reg [31:0] BusB_in;
    reg [1:0] ALUop_in;
    reg [31:0] ALU_A_in;
    reg [31:0] ALU_B_in;

    wire [31:0] ALU_B_out;
    wire [31:0] ALU_A_out;
    wire [1:0] ALUop_out;
    wire [31:0] BusB_out;
    wire MemRead_out;
    wire MemWrite_out;
    wire RegWrite_out;
    wire [1:0] WB_data_out;
    wire [3:0] Rd_out;
    wire [31:0] ReturnAddress_out;
    wire Stall_out;

    ID_EX uut (
        .clk(clk),
        .Stall(Stall),
        .ReturnAddress_in(ReturnAddress_in),
        .Rd_in(Rd_in),
        .WB_data_in(WB_data_in),
        .RegWrite_in(RegWrite_in),
        .MemWrite_in(MemWrite_in),
        .MemRead_in(MemRead_in),
        .BusB_in(BusB_in),
        .ALUop_in(ALUop_in),
        .ALU_A_in(ALU_A_in),
        .ALU_B_in(ALU_B_in),
        .ALU_B_out(ALU_B_out),
        .ALU_A_out(ALU_A_out),
        .ALUop_out(ALUop_out),
        .BusB_out(BusB_out),
        .MemRead_out(MemRead_out),
        .MemWrite_out(MemWrite_out),
        .RegWrite_out(RegWrite_out),
        .WB_data_out(WB_data_out),
        .Rd_out(Rd_out),
        .ReturnAddress_out(ReturnAddress_out),
        .Stall_out(Stall_out)
    );

    initial begin
        $display("Starting testbench...");
        $monitor("Time=%0t | Stall=%b | RegWrite_out=%b | ALU_A_out=%h | Rd_out=%0d",
                  $time, Stall, RegWrite_out, ALU_A_out, Rd_out);

        Stall = 0;
        ReturnAddress_in = 32'h00400020;
        Rd_in = 4'd3;
        WB_data_in = 2'b10;
        RegWrite_in = 1;
        MemWrite_in = 0;
        MemRead_in = 1;
        BusB_in = 32'hCAFEBABE;
        ALUop_in = 2'b01;
        ALU_A_in = 32'hDEADBEEF;
        ALU_B_in = 32'hFACEFEED;

        #20;

        Stall = 1;
        ReturnAddress_in = 32'h00400024;
        Rd_in = 4'd4;
        WB_data_in = 2'b01;
        RegWrite_in = 0;
        MemWrite_in = 1;
        MemRead_in = 0;
        BusB_in = 32'h12345678;
        ALUop_in = 2'b10;
        ALU_A_in = 32'hAAAAAAAA;
        ALU_B_in = 32'hBBBBBBBB;

        #20;

        Stall = 0;
        ReturnAddress_in = 32'h00400028;
        Rd_in = 4'd5;
        WB_data_in = 2'b00;
        RegWrite_in = 1;
        MemWrite_in = 1;
        MemRead_in = 1;
        BusB_in = 32'hABCD1234;
        ALUop_in = 2'b11;
        ALU_A_in = 32'h12344321;
        ALU_B_in = 32'h56789ABC;

        #20;

        $finish;
    end

endmodule
