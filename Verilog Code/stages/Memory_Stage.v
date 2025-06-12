`include "src/Memory.v"

module Memory_Stage (
    input wire clk,
    input wire reset,
    input wire RegWrite_MEM_in,
    input wire [31:0] BusB,
    input wire MemWrite,
    input wire MemRead,
    input wire [1:0] WBdata,
    input wire [3:0] Rd_MEM_in,
    input wire [31:0] ALU_Result,
    input wire [31:0] ReturnAddress,

    output reg RegWrite_MEM_out,
    output reg [3:0] Rd_MEM_out,
    output reg [31:0] Data
);

    wire [31:0] Memory_Data;

    Memory memory (
        .clk(clk),
        .MemW(MemWrite),
        .MemR(MemRead),
        .address(ALU_Result[15:0]),
        .Data_in(BusB),
        .Data_out(Memory_Data)
    );


    always @(*) begin

        if (WBdata == 2'b00) begin
            Data = Memory_Data; 
        end else if (WBdata == 2'b01) begin
            Data = ALU_Result;
        end else if (WBdata == 2'b10) begin
            Data = ReturnAddress;
        end else begin
            Data = 32'hxxxxxxxx;
        end

        RegWrite_MEM_out = RegWrite_MEM_in;
        Rd_MEM_out = Rd_MEM_in;

    end


endmodule