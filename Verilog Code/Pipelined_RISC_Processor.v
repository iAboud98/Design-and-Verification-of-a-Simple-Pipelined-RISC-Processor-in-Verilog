`include "stages/Fetch_Stage.v"
`include "stages/Decode_Stage.v"
`include "stages/Excution_Stage.v"
`include "stages/Memory_Stage.v"
// `include "stages/WriteBack_Stage.v"
`include "src/IF_ID.v"
`include "src/ID_EX.v"
`include "src/EX_MEM.v"
`include "src/MEM_WB.v"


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
    wire [31:0] Ext_Imm;
    wire [31:0] BusA;
    wire [5:0] OP;
    wire Zero, LT, GT;
    wire Kill, Stall, Delay;
    wire LDWSDW;

    // Wires for outputs
    wire [31:0] Instruction;
    wire [31:0] NextPC;
    wire [31:0] Return_Address;
    wire [31:0] PC_Fetch;
    wire [31:0] NextPC_IFID;
    wire [31:0] Instruction_IFID;


    // Instantiate Fetch_Stage
    Fetch_Stage fetch_stage (
        .clk(clk),
        .reset(reset),
        .OP(OP),
        .Zero(Zero),
        .LT(LT),
        .GT(GT),
        .Delay(Delay),
        .LDW_SDW(LDWSDW),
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


    // always @(posedge clk) begin
    //     if ($time == 5) begin
    //         $strobe("\nTime: %4t | Fetch Stage Inputs", $time);
    //         $strobe("    OP = %02h | Zero = %b | LT = %b | GT = %b", OP, Zero, LT, GT);
    //         $strobe("    Delay = %b | LDW_SDW = %b | Stall = %b | Kill = %b", Delay, LDWSDW, Stall, Kill);
    //         $strobe("    BusA = 0x%08h | Ext_Imm = 0x%08h", BusA, Ext_Imm);
    //         $strobe("    NextPC_IFID = 0x%08h | Instruction_IFID = 0x%08h", NextPC_IFID, Instruction_IFID);
    //     end
    // end



    // always @(posedge clk) begin
    //     if ($time == 5) begin
    //         $strobe("\nTime: %4t | Fetch Stage Outputs", $time);
    //         $strobe("    PC_Fetch        = 0x%08h", PC_Fetch);
    //         $strobe("    Instruction     = 0x%08h | Binary: %032b", Instruction, Instruction);
    //         $strobe("    NextPC          = 0x%08h", NextPC);
    //         $strobe("    Return_Address  = 0x%08h", Return_Address);
    //     end
    // end


    IF_ID if_id (
        .clk(clk),
        .reset(reset),
        .Delay(Delay),
        .instruction_in(Instruction),
        .NextPC_in(NextPC),

        .instruction_out(Instruction_IFID),
        .NextPC_out(NextPC_IFID)
    );
    
    wire [31:0] ALU_result_EX;

    wire [31:0] Data_MEM, Data_WB;

    //out
    wire [1:0] ALUop_out, WBdata_Decode;
    wire [3:0] Rd_Decode, Rd_EX, Rd_MEM, Rd_WB;
    wire MemWrie_Decode, MemRead_Decode, RegWrite_Decode, RegWrite_EX, Stall_EX, MEMRead_EX;
    wire RegWrite_MEM, RegWrite_WB;
    wire [31:0] ALU_A, ALU_B, BusB;


    Decode_Stage decode_stage (
        .clk(clk),
        .reset(reset),
        .instruction_in(Instruction_IFID),
        .PC_Fetch(PC_Fetch),
        .RegWrite_WB(RegWrite_WB),
        .RegWrite_EX(RegWrite_EX),
        .RegWrite_MEM(RegWrite_MEM),
        .Rd_WB(Rd_WB),
        .Rd_EX(Rd_EX),
        .Rd_MEM(Rd_MEM),
        .Data_WB(Data_WB),
        .Data_MEM(Data_MEM),
        .MEMRead_EX(MEMRead_EX),
        .Stall_EX(Stall_EX),
        .ALU_result_EX(ALU_result_EX),

        .ALUop_out(ALUop_out),
        .LDWSDW(LDWSDW),
        .MemWrite_out(MemWrie_Decode),
        .Ext_Imm(Ext_Imm),
        .MemRead_out(MemRead_Decode),
        .WBdata_out(WBdata_Decode),
        .RegWrite_out(RegWrite_Decode),
        .Rd_Decode(Rd_Decode),
        .ALU_A(ALU_A),
        .ALU_B(ALU_B),
        .BusB(BusB),
        .Zero(Zero),
        .LT(LT),
        .GT(GT),
        .OP(OP),
        .BusA(BusA),
        .Delay(Delay),
        .Kill(Kill),
        .Stall(Stall)
    );

    // always @(posedge clk) begin
    //     $strobe("\nTime: %4t | Decode Stage Outputs", $time);
        
    //     $strobe("    ALUop_out = %02b | WBdata_out = %02b", ALUop_out, WBdata_Decode);
    //     $strobe("    MemRead_out = %b | MemWrite_out = %b | RegWrite_out = %b", 
    //             MemRead_Decode, MemWrie_Decode, RegWrite_Decode);
    //     $strobe("    LDWSDW = %b | Rd_Decode = %01h", LDWSDW, Rd_Decode);
    //     $strobe("    Ext_Imm = 0x%08h", Ext_Imm);

    //     $strobe("    ALU_A = 0x%08h | ALU_B = 0x%08h | BusB = 0x%08h | BusA = 0x%08h", 
    //             ALU_A, ALU_B, BusB, BusA);

    //     $strobe("    OP = %02h | Zero = %b | LT = %b | GT = %b", OP, Zero, LT, GT);

    //     $strobe("    Delay = %b | Kill = %b | Stall = %b", Delay, Kill, Stall);
    // end



    wire [31:0] ALU_B_out, ALU_A_out, BusB_out, Return_Address_out_IDEX;
    wire [1:0] ALUop_out_IDEX, WBdata_out_IDEX;
    wire MemWrite_out_IDEX, RegWrite_out_IDEX;

    ID_EX id_ex (
        .clk(clk),
        .reset(reset),
        .Stall(Stall),
        .ReturnAddress_in(Return_Address),
        .Rd_in(Rd_Decode),
        .WB_data_in(WBdata_Decode),
        .RegWrite_in(RegWrite_Decode),
        .MemWrite_in(MemWrie_Decode),
        .MemRead_in(MemRead_Decode),
        .BusB_in(BusB),
        .ALUop_in(ALUop_out),
        .ALU_A_in(ALU_A),
        .ALU_B_in(ALU_B),

        .ALU_B_out(ALU_B_out),
        .ALU_A_out(ALU_A_out),
        .ALUop_out(ALUop_out_IDEX),
        .BusB_out(BusB_out),
        .MemRead_out(MEMRead_EX), 
        .MemWrite_out(MemWrite_out_IDEX), 
        .RegWrite_out(RegWrite_EX),
        .WB_data_out(WBdata_out_IDEX), 
        .Rd_out(Rd_EX), 
        .ReturnAddress_out(Return_Address_out_IDEX),
        .Stall_out(Stall_EX) 
    );

    Excution_Stage excution_stage (
        .ALUOp(ALUop_out_IDEX),
        .ALU_A(ALU_A_out),
        .ALU_B(ALU_B_out),

        .ALU_result(ALU_result_EX)
    );

    // always @(posedge clk) begin
    //     $strobe("\nTime: %4t", $time);

    //     $strobe("ID_EX Outputs:");
    //     $strobe("    Return_Address_out_IDEX = 0x%08h", Return_Address_out_IDEX);
    //     $strobe("    Rd_EX = %01h | RegWrite_EX = %b", Rd_EX, RegWrite_EX);
    //     $strobe("    MemRead_EX = %b | MemWrite_out_IDEX = %b", MEMRead_EX, MemWrite_out_IDEX);
    //     $strobe("    WBdata_out_IDEX = %02b", WBdata_out_IDEX);
    //     $strobe("    ALU_A_out = 0x%08h | ALU_B_out = 0x%08h", ALU_A_out, ALU_B_out);
    //     $strobe("    ALUop_out_IDEX = %02b | BusB_out = 0x%08h", ALUop_out_IDEX, BusB_out);
    //     $strobe("    Stall_EX = %b", Stall_EX);

    //     $strobe("Execution Stage Output:");
    //     $strobe("    ALU_result_EX = 0x%08h", ALU_result_EX);
    // end



    wire [31:0] BusB_MEM, ReturnAddress_MEM, ALU_result_MEM;
    wire [1:0] WBdata_MEM;
    wire MemRead_MEM, MemWrite_MEM;

    EX_MEM ex_mem(
        .clk(clk),
        .reset(reset),
        .RegW_EX(RegWrite_EX),
        .MemWrite_EX(MemWrite_out_IDEX),
        .MemRead_EX(MEMRead_EX),
        .WBdata_EX(WBdata_out_IDEX),
        .Rd_EX(Rd_EX),
        .ReturnAddress_EX(Return_Address_out_IDEX),
        .BusB_EX(BusB_out),
        .Result_EX(ALU_result_EX),

        .ReturnAddress_Mem(ReturnAddress_MEM),
        .BusB_Mem(BusB_MEM),
        .Result_Mem(ALU_result_MEM),
        .Rd_MEM(Rd_MEM),
        .WBdata_Mem(WBdata_MEM),
        .RegW_Mem(RegWrite_MEM),
        .MemWrite_Mem(MemWrite_MEM),
        .MemRead_Mem(MemRead_MEM)
    );

    // always @(posedge clk) begin
    //     $strobe("\nTime: %4t | EX_MEM Inputs", $time);
    //     $strobe("    RegW_EX = %b | MemWrite_EX = %b | MemRead_EX = %b", RegWrite_EX, MemWrite_out_IDEX, MEMRead_EX);
    //     $strobe("    WBdata_EX = %02b | Rd_EX = %01h", WBdata_out_IDEX, Rd_EX);
    //     $strobe("    ReturnAddress_EX = 0x%08h", Return_Address_out_IDEX);
    //     $strobe("    BusB_EX = 0x%08h | Result_EX = 0x%08h", BusB_out, ALU_result_EX);
    // end


    Memory_Stage memory_stage (
        .clk(clk),
        .BusB(BusB_MEM),
        .MemWrite(MemWrite_MEM),
        .MemRead(MemRead_MEM),
        .WBdata(WBdata_MEM),
        .ALU_Result(ALU_result_MEM),
        .ReturnAddress(ReturnAddress_MEM),
        
        .Data(Data_MEM)
    );


    MEM_WB mem_wb (
        .clk(clk),
        .reset(reset),
        .RegW_Mem(RegWrite_MEM),
        .Rd_Mem(Rd_MEM),
        .Data_Mem(Data_MEM),
        
        .RegW_WB(RegWrite_WB),
        .Rd_WB(Rd_WB),
        .Data_WB(Data_WB)
    );

    // always @(posedge clk) begin
    //     $strobe("\nTime: %4t | MEM_WB Outputs", $time);
    //     $strobe("    RegWrite_WB = %b | Rd_WB = %01h", RegWrite_WB, Rd_WB);
    //     $strobe("    Data_WB     = 0x%08h", Data_WB);
    // end



    // wire RegWrite_WB_out;
    // wire [3:0] Rd_WB_out;
    // wire [31:0] Data_WB_out;

    // WriteBack_Stage writeback_stage (
    //     .RegWrite_WB_in(RegWrite_WB),
    //     .Data_WB_in(Data_WB),
    //     .Rd_WB_in(Rd_WB),

    //     .RegWrite_WB_out(),
    //     .Data_WB_out(),
    //     .Rd_WB_out()
    // );

endmodule