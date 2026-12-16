// Pipelined_RISC_Processor: 5-stage pipelined 32-bit RISC processor
// (fetch, decode, execute, memory, write-back), a one-to-one translation of
// the Logisim design in Datapath.circ.
//
// Compile from the "Verilog Code" directory, e.g.
//   iverilog -g2012 -o sim.out testbench/tb_Processor.v && vvp sim.out

`include "src/PC_Control.v"
`include "src/Instructions_Cache.v"
`include "src/Control_Unit.v"
`include "src/ImmExtender.v"
`include "src/RegistersFile.v"
`include "src/Forward.v"
`include "src/ALU_Comparator.v"
`include "src/Kill_Detection.v"
`include "src/Stall_Detection.v"
`include "src/ALU.v"
`include "src/Memory.v"
`include "src/IF_ID.v"
`include "src/ID_EX.v"
`include "src/EX_MEM.v"
`include "src/MEM_WB.v"
`include "stages/Fetch_Stage.v"
`include "stages/Decode_Stage.v"
`include "stages/Excution_Stage.v"
`include "stages/Memory_Stage.v"

module Pipelined_RISC_Processor (
    input clk,
    input reset
);

    // ---------------- IF ----------------
    wire [31:0] Instruction, NextPC, Return_Address, PC_Fetch;
    wire [31:0] Instruction_IFID, NextPC_IFID;

    // ---------------- ID ----------------
    wire [5:0]  OP;
    wire        Zero, LT, GT;
    wire        Kill, Stall, Delay, LDWSDW, SecondCycle;
    wire [31:0] Ext_Imm, BusA, ALU_A, ALU_B, BusB;
    wire [1:0]  ALUop_ID, WBdata_ID;
    wire [3:0]  Rd_ID;
    wire        MemWrite_ID, MemRead_ID, RegWrite_ID;

    // ---------------- EX ----------------
    wire [31:0] ALU_A_EX, ALU_B_EX, BusB_EX, ReturnAddress_EX, ALU_result_EX;
    wire [1:0]  ALUop_EX, WBdata_EX;
    wire [3:0]  Rd_EX;
    wire        MemWrite_EX, MemRead_EX, RegWrite_EX, Stall_EX;

    // ---------------- MEM ----------------
    wire [31:0] BusB_MEM, ReturnAddress_MEM, ALU_result_MEM, Data_MEM;
    wire [1:0]  WBdata_MEM;
    wire [3:0]  Rd_MEM;
    wire        MemRead_MEM, MemWrite_MEM, RegWrite_MEM;

    // ---------------- WB ----------------
    wire [31:0] Data_WB;
    wire [3:0]  Rd_WB;
    wire        RegWrite_WB;

    Fetch_Stage fetch_stage (
        .clk(clk), .reset(reset),
        .OP(OP), .Zero(Zero), .LT(LT), .GT(GT),
        .Delay(Delay), .LDW_SDW(LDWSDW),
        .BusA(BusA), .Ext_Imm(Ext_Imm),
        .Stall(Stall), .Kill(Kill),
        .NextPC_IFID(NextPC_IFID), .Instruction_IFID(Instruction_IFID),
        .Instruction(Instruction), .NextPC(NextPC),
        .Return_Address(Return_Address), .PC_Fetch(PC_Fetch)
    );

    IF_ID if_id (
        .clk(clk), .reset(reset), .Delay(Delay),
        .instruction_in(Instruction), .NextPC_in(NextPC),
        .instruction_out(Instruction_IFID), .NextPC_out(NextPC_IFID)
    );

    Decode_Stage decode_stage (
        .clk(clk), .reset(reset),
        .instruction_in(Instruction_IFID), .PC_Fetch(PC_Fetch),
        .RegWrite_WB(RegWrite_WB), .RegWrite_EX(RegWrite_EX), .RegWrite_MEM(RegWrite_MEM),
        .Rd_WB(Rd_WB), .Rd_EX(Rd_EX), .Rd_MEM(Rd_MEM),
        .Data_WB(Data_WB), .Data_MEM(Data_MEM),
        .MEMRead_EX(MemRead_EX), .Stall_EX(Stall_EX), .ALU_result_EX(ALU_result_EX),

        .ALUop_out(ALUop_ID), .LDWSDW(LDWSDW), .MemWrite_out(MemWrite_ID),
        .Ext_Imm(Ext_Imm), .MemRead_out(MemRead_ID), .WBdata_out(WBdata_ID),
        .RegWrite_out(RegWrite_ID), .Rd_Decode(Rd_ID),
        .ALU_A(ALU_A), .ALU_B(ALU_B), .BusB(BusB),
        .Zero(Zero), .LT(LT), .GT(GT), .OP(OP), .BusA(BusA),
        .Delay(Delay), .Kill(Kill), .Stall(Stall), .SecondCycle(SecondCycle)
    );

    ID_EX id_ex (
        .clk(clk), .reset(reset), .Stall(Stall),
        .ReturnAddress_in(Return_Address), .Rd_in(Rd_ID), .WB_data_in(WBdata_ID),
        .RegWrite_in(RegWrite_ID), .MemWrite_in(MemWrite_ID), .MemRead_in(MemRead_ID),
        .BusB_in(BusB), .ALUop_in(ALUop_ID), .ALU_A_in(ALU_A), .ALU_B_in(ALU_B),

        .ALU_B_out(ALU_B_EX), .ALU_A_out(ALU_A_EX), .ALUop_out(ALUop_EX),
        .BusB_out(BusB_EX), .MemRead_out(MemRead_EX), .MemWrite_out(MemWrite_EX),
        .RegWrite_out(RegWrite_EX), .WB_data_out(WBdata_EX), .Rd_out(Rd_EX),
        .ReturnAddress_out(ReturnAddress_EX), .Stall_out(Stall_EX)
    );

    Excution_Stage excution_stage (
        .ALUOp(ALUop_EX), .ALU_A(ALU_A_EX), .ALU_B(ALU_B_EX),
        .ALU_result(ALU_result_EX)
    );

    EX_MEM ex_mem (
        .clk(clk), .reset(reset),
        .RegW_EX(RegWrite_EX), .MemWrite_EX(MemWrite_EX), .MemRead_EX(MemRead_EX),
        .WBdata_EX(WBdata_EX), .Rd_EX(Rd_EX), .ReturnAddress_EX(ReturnAddress_EX),
        .BusB_EX(BusB_EX), .Result_EX(ALU_result_EX),

        .ReturnAddress_Mem(ReturnAddress_MEM), .BusB_Mem(BusB_MEM),
        .Result_Mem(ALU_result_MEM), .Rd_MEM(Rd_MEM), .WBdata_Mem(WBdata_MEM),
        .RegW_Mem(RegWrite_MEM), .MemWrite_Mem(MemWrite_MEM), .MemRead_Mem(MemRead_MEM)
    );

    Memory_Stage memory_stage (
        .clk(clk), .BusB(BusB_MEM), .MemWrite(MemWrite_MEM), .MemRead(MemRead_MEM),
        .WBdata(WBdata_MEM), .ALU_Result(ALU_result_MEM), .ReturnAddress(ReturnAddress_MEM),
        .Data(Data_MEM)
    );

    // Write-back: MEM/WB feeds the register file write port in the decode stage.
    MEM_WB mem_wb (
        .clk(clk), .reset(reset),
        .RegW_Mem(RegWrite_MEM), .Rd_Mem(Rd_MEM), .Data_Mem(Data_MEM),
        .RegW_WB(RegWrite_WB), .Rd_WB(Rd_WB), .Data_WB(Data_WB)
    );

endmodule
