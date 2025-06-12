`include "src/ALU.v"

module Excution_Stage(
    input wire [3:0] Rd_EX_in,
    input wire [1:0] WBdata_EX_in,
    input wire RegWrite_EX_in,
    input wire MemWrie_EX_in,
    input wire MemRead_EX_in,
    input wire [31:0] BusB_EX_in,
    input wire [1:0] ALUOp_EX_in,
    input wire [31:0] ALU_A,
    input wire [31:0] ALU_B,
    input wire [31:0] ReturnAddress_EX_in,

    output     RegWrite_EX_out,
    output     [31:0] BusB_EX_out,
    output     MemWrite_EX_out,
    output     MemRead_EX_out,
    output     [1:0] WBdata_EX_out,
    output     [3:0] Rd_EX_out,
    output     [31:0] ALU_Result,
    output     [31:0] ReturnAddress_EX_out
);

    ALU alu (.A(ALU_A), .B(ALU_B), .ALUop(ALUOp_EX_in), .OUT(ALU_Result), .Z(), .LT(), .GT());

    assign RegWrite_EX_out = RegWrite_EX_in;
    assign MemWrite_EX_out = MemWrie_EX_in;
    assign MemRead_EX_out = MemRead_EX_in;
    assign WBdata_EX_out = WBdata_EX_in;
    assign BusB_EX_out = BusB_EX_in;
    assign Rd_EX_out = Rd_EX_in;
    assign ReturnAddress_EX_out = ReturnAddress_EX_in;

endmodule
