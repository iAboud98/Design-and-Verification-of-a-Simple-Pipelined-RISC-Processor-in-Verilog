`include "stages/Fetch_Stage.v"
// `include "stages/Decode_Stage.v"
// `include "stages/Excution_Stage.v"
// `include "stages/Memory_Stage.v"
// `include "stages/WriteBack_Stage.v"
// `include "src/IF_ID.v"
// `include "src/ID_EX.v"
// `include "src/EX_MEM.v"
// `include "src/MEM_WB.v"


module Pipelined_RISC_Processor ();
    
    reg clk = 0;
    reg reset = 1;

    // Clock generation
    always #5 clk = ~clk;

    // Release reset after 5 time units
    initial #5 reset = 0;

    // End simulation after some time
    initial begin
        #250;
        $finish;
    end

    // Declare all inputs to Fetch_Stage
    reg [5:0]  OP = 6'b0;
    reg        Zero = 1'b1;
    reg        LT = 1'b0;
    reg        GT = 1'b0;
    reg        Delay = 1'b0;
    reg        LDW_SDW = 1'b0;
    reg [31:0] BusA = 32'b0;
    reg [31:0] Ext_Imm = 32'b0;
    reg        Stall = 1'b0;
    reg        Kill = 1'b0;
    reg [31:0] NextPC_IFID = 32'b0;
    reg [31:0] Instruction_IFID = 32'b0;

    // Wires for outputs
    wire [31:0] Instruction;
    wire [31:0] NextPC;
    wire [31:0] Return_Address;
    wire [31:0] PC_Fetch;


    // Instantiate Fetch_Stage
    Fetch_Stage fetch_stage (
        .clk(clk),
        .reset(reset),
        .OP(OP),
        .Zero(Zero),
        .LT(LT),
        .GT(GT),
        .Delay(Delay),
        .LDW_SDW(LDW_SDW),
        .BusA(BusA),
        .Ext_Imm(Ext_Imm),
        .Stall(Stall),
        .Kill(Kill),
        .NextPC_IFID(NextPC_IFID),
        .Instruction_IFID(Instruction_IFID),
        
        .Instruction(Instruction),
        .NextPC(NextPC), 
        .Return_Address(Return_Address),
        .PC_Fetch(PC_Fetch)
    );

endmodule

    // wire Delay_Decode;
    // wire [31:0] PC_to_Decode, instruction_to_Decode;
    // IF_ID if_id (
    //     .clk(clk),
    //     .reset(reset),
    //     .Delay(Delay_Decode),
    //     .instruction_in(instruction_Fetch),

    //     .instruction_out(instruction_to_Decode)
    // );


    // // //-> outputs
    // wire MemWrite_out, MemRead_out, RegWrite_out, Stall_EX, RegWrite_EX, MEMRead_EX, RegWrite_MEM, RegWrite_WB;
    // wire [1:0] ALUop_out, WBdata_out;
    // wire [3:0] Rd_Decode, Rd_EX, Rd_MEM, Rd_WB;
    // wire [31:0] ALU_A, ALU_B, BusB, ReturnAddress, ALU_result_EX, Data_MEM, Data_WB;
    

    // Decode_Stage decode_stage (
    //     .reset(reset),
    //     .clk(clk),
    //     .instruction_in(instruction_to_Decode),
    //     .NextPC_in(PC_to_Decode),
    //     .Stall_EX(Stall_EX),
    //     .Rd_WB(Rd_WB),
    //     .RegWrite_WB(RegWrite_WB),
    //     .Data_WB(Data_WB),
    //     .Rd_EX(Rd_EX),
    //     .Rd_MEM(Rd_MEM),
    //     .RegWrite_EX(RegWrite_EX),
    //     .MEMRead_EX(MEMRead_EX),
    //     .RegWrite_MEM(RegWrite_MEM),
    //     .ALU_result_EX(ALU_result_EX),
    //     .Data_MEM(Data_MEM),
    //     .PC_Fetch(NextPC_Fetch),

    //     .ALUop_out(ALUop_out),
    //     .MemWrite_out(MemWrite_out),
    //     .MemRead_out(MemRead_out),
    //     .WBdata_out(WBdata_out),
    //     .RegWrite_out(RegWrite_out),
    //     .Rd_Decode(Rd_Decode),
    //     .instruction_out(instruction_from_Decode),
    //     .NextPC_out(PC_from_Decode),
    //     .ALU_A(ALU_A),
    //     .ALU_B(ALU_B),
    //     .BusB(BusB),
    //     .ReturnAddress(ReturnAddress),
    //     .Kill(Kill_Decode),
    //     .Delay(Delay_Decode),
    //     .Stall(Stall_Decode)
    // );

    // wire [31:0] ALU_A_EX, ALU_B_EX, BusB_EX, ReturnAddress_EX;
    // wire [1:0] ALUop_EX, WBdata_EX;
    // wire MEMWrite_EX;

    // ID_EX id_ex (
    //     .clk(clk),
    //     .reset(reset),
    //     .Stall(Stall_Decode),
    //     .ReturnAddress_in(ReturnAddress),
    //     .Rd_in(Rd_Decode),
    //     .WB_data_in(WBdata_out),
    //     .RegWrite_in(RegWrite_out),
    //     .MemWrite_in(MemWrite_out),
    //     .MemRead_in(MemRead_out),
    //     .BusB_in(BusB),
    //     .ALUop_in(ALUop_out),
    //     .ALU_A_in(ALU_A),
    //     .ALU_B_in(ALU_B),

    //     .ALU_B_out(ALU_B_EX),
    //     .ALU_A_out(ALU_A_EX),
    //     .ALUop_out(ALUop_EX),
    //     .BusB_out(BusB_EX),
    //     .MemRead_out(MEMRead_EX),
    //     .MemWrite_out(MEMWrite_EX),
    //     .RegWrite_out(RegWrite_EX),
    //     .WB_data_out(WBdata_EX),
    //     .Rd_out(Rd_EX),
    //     .ReturnAddress_out(ReturnAddress_EX),
    //     .Stall_out(Stall_EX)
    // );

    // wire [31:0] BusB_EX_out, ReturnAddress_EX_out;
    // wire [3:0] Rd_EX_out;
    // wire [1:0] WBdata_EX_out;
    // wire RegWrite_EX_out, MEMWrite_EX_out, MEMRead_EX_out;
    // Excution_Stage excution_stage (
    //     .Rd_EX_in(Rd_EX),
    //     .WBdata_EX_in(WBdata_EX),
    //     .RegWrite_EX_in(RegWrite_EX),
    //     .MemWrie_EX_in(MEMWrite_EX),
    //     .MemRead_EX_in(MEMRead_EX),
    //     .BusB_EX_in(BusB_EX),
    //     .ALUOp_EX_in(ALUop_EX),
    //     .ALU_A(ALU_A_EX),
    //     .ALU_B(ALU_B_EX),
    //     .ReturnAddress_EX_in(ReturnAddress_EX),

    //     .RegWrite_EX_out(RegWrite_EX_out),
    //     .BusB_EX_out(BusB_EX_out),
    //     .MemWrite_EX_out(MEMWrite_EX_out),
    //     .MemRead_EX_out(MEMRead_EX_out),
    //     .WBdata_EX_out(WBdata_EX_out),
    //     .Rd_EX_out(Rd_EX_out),
    //     .ALU_Result(ALU_result_EX),
    //     .ReturnAddress_EX_out(ReturnAddress_EX_out)
    // );

    // wire [31:0] BusB_MEM, ReturnAddress_MEM, ALU_result_MEM;
    // wire [1:0] WBdata_MEM;
    // wire MemRead_MEM, MemWrite_MEM;
    // EX_MEM ex_mem(

    //     .clk(clk),
    //     .reset(reset),
    //     .RegW_EX(RegWrite_EX_out),
    //     .MemWrite_EX(MEMWrite_EX_out),
    //     .MemRead_EX(MEMReMEMRead_EX_outad_EX),
    //     .WBdata_EX(WBdata_EX_out),
    //     .Rd_EX(Rd_EX_out),
    //     .ReturnAddress_EX(ReturnAddress_EX),
    //     .BusB_EX(BusB_EX_out),
    //     .Result_EX(ALU_result_EX),

    //     .ReturnAddress_Mem(ReturnAddress_MEM),
    //     .BusB_Mem(BusB_MEM),
    //     .Result_Mem(ALU_result_MEM),
    //     .Rd_MEM(Rd_MEM),
    //     .WBdata_Mem(WBdata_MEM),
    //     .RegW_Mem(RegWrite_MEM),
    //     .MemWrite_Mem(MemWrite_MEM),
    //     .MemRead_Mem(MemRead_MEM)
    // );

    // Memory_Stage memory_stage (
    //     .clk(clk),
    //     .RegWrite_MEM_in(RegWrite_MEM),
    //     .BusB(BusB_MEM),
    //     .MemWrite(MemWrite_MEM),
    //     .MemRead(MemRead_MEM),
    //     .WBdata(WBdata_MEM),
    //     .Rd_MEM_in(Rd_MEM),
    //     .ALU_Result(ALU_result_MEM),
    //     .ReturnAddress(ReturnAddress_MEM),
        
    //     .RegWrite_MEM_out(RegWrite_MEM),
    //     .Rd_MEM_out(Rd_MEM),
    //     .Data(Data_MEM)
    // );

    // MEM_WB mem_wb (
    //     .clk(clk),
    //     .reset(reset),
    //     .RegW_Mem(RegWrite_MEM),
    //     .Rd_Mem(Rd_MEM),
    //     .Data_Mem(Data_MEM),
        
    //     .RegW_WB(RegWrite_WB),
    //     .Rd_WB(Rd_WB),
    //     .Data_WB(Data_WB)
    // );

    // wire RegWrite_WB_out;
    // wire [3:0] Rd_WB_out;
    // wire [31:0] Data_WB_out;

    // WriteBack_Stage writeback_stage (
    //     .RegWrite_WB_in(RegWrite_WB),
    //     .Data_WB_in(Data_WB),
    //     .Rd_WB_in(Rd_WB),

    //     .RegWrite_WB_out(RegWrite_WB_out),
    //     .Data_WB_out(Data_WB_out),
    //     .Rd_WB_out(Rd_WB_out)
    // );

// endmodule