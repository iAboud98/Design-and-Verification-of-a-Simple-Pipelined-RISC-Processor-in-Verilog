// Decode stage: control unit, register file, immediate, forwarding muxes,
// branch comparator and hazard detection.
module Decode_Stage (
    input         clk,
    input         reset,
    input  [31:0] instruction_in,
    input  [31:0] PC_Fetch,
    input         RegWrite_WB, RegWrite_EX, RegWrite_MEM,
    input  [3:0]  Rd_WB, Rd_EX, Rd_MEM,
    input  [31:0] Data_WB, Data_MEM,
    input         MEMRead_EX,
    input         Stall_EX,
    input  [31:0] ALU_result_EX,

    output [1:0]  ALUop_out,
    output        LDWSDW,
    output        MemWrite_out,
    output [31:0] Ext_Imm,
    output        MemRead_out,
    output [1:0]  WBdata_out,
    output        RegWrite_out,
    output [3:0]  Rd_Decode,
    output [31:0] ALU_A,
    output [31:0] ALU_B,
    output [31:0] BusB,
    output        Zero, LT, GT,
    output [5:0]  OP,
    output [31:0] BusA,
    output        Delay,
    output        Kill,
    output        Stall,
    output        SecondCycle
);

    // instruction fields: Opcode(6) Rd(4) Rs(4) Rt(4) Imm(14)
    wire [13:0] imm = instruction_in[13:0];
    wire [3:0]  Rt  = instruction_in[17:14];
    wire [3:0]  Rs  = instruction_in[21:18];
    wire [3:0]  Rd  = instruction_in[25:22];
    assign OP       = instruction_in[31:26];

    wire Error = Rd[0];         // odd destination register (checked for LDW/SDW)

    wire       RegWrite, RegSrc, ExtOp;
    wire [1:0] ALUSrc, RaNeeded, RbNeeded;

    Control_Unit control_unit (
        .clk(clk), .reset(reset), .OP(OP), .Error(Error), .stall(Stall_EX),
        .RegWrite(RegWrite), .MemRead(MemRead_out), .MemWrite(MemWrite_out),
        .ALUSrc(ALUSrc), .RegSrc(RegSrc), .WBdata(WBdata_out), .ALUop(ALUop_out),
        .ExtOp(ExtOp), .delay(Delay), .LDWSDW(LDWSDW), .secondCycle(SecondCycle),
        .RA_needed(RaNeeded), .RB_needed(RbNeeded)
    );

    // immediate (+1 in the second cycle of LDW/SDW)
    wire [31:0] Extend_out;
    ImmExtender imm_extender (.Imm(imm), .extension_op(ExtOp), .ImmExt(Extend_out));
    assign Ext_Imm = SecondCycle ? (Extend_out + 32'd1) : Extend_out;

    // register numbers (Rd+1 in the second cycle of LDW/SDW)
    wire [3:0] Rd_cycle = SecondCycle ? (Rd + 4'd1) : Rd;
    wire [3:0] Ra = Rs;
    wire [3:0] Rb = RegSrc ? Rd_cycle : Rt;
    assign Rd_Decode = Rd_cycle;

    wire [31:0] RegFile_out_B;
    RegistersFile register_file (
        .clk(clk), .reset(reset),
        .RA(Ra), .RB(Rb), .RW(Rd_WB), .RegWrite(RegWrite_WB), .BusW(Data_WB),
        .BusA(BusA), .BusB(RegFile_out_B)
    );

    // forwarding
    wire [1:0] sel1, sel2;
    Forward forwardA (.Ra(Ra), .Rd_EX(Rd_EX), .Rd_MEM(Rd_MEM), .Rd_WB(Rd_WB),
                      .RegWrite_EX(RegWrite_EX), .MEMRead_EX(MEMRead_EX),
                      .RegWrite_MEM(RegWrite_MEM), .RegWrite_WB(RegWrite_WB), .Forward(sel1));
    Forward forwardB (.Ra(Rb), .Rd_EX(Rd_EX), .Rd_MEM(Rd_MEM), .Rd_WB(Rd_WB),
                      .RegWrite_EX(RegWrite_EX), .MEMRead_EX(MEMRead_EX),
                      .RegWrite_MEM(RegWrite_MEM), .RegWrite_WB(RegWrite_WB), .Forward(sel2));

    wire [1:0] ALUA_sel = sel1 & RaNeeded;
    wire [1:0] ALUB_sel = sel2 & RbNeeded;

    assign ALU_A = (ALUA_sel == 2'b00) ? BusA :
                   (ALUA_sel == 2'b01) ? ALU_result_EX :
                   (ALUA_sel == 2'b10) ? Data_MEM : Data_WB;

    assign BusB  = (ALUB_sel == 2'b00) ? RegFile_out_B :
                   (ALUB_sel == 2'b01) ? ALU_result_EX :
                   (ALUB_sel == 2'b10) ? Data_MEM : Data_WB;

    // ALUSrc: 00 = BusB, 01 = immediate, 10 = zero (branches compare Rs with 0)
    assign ALU_B = (ALUSrc == 2'b00) ? BusB :
                   (ALUSrc == 2'b01) ? Ext_Imm : 32'b0;

    ALU_Comparator alu_comparator (.ALU_A(ALU_A), .ALU_B(ALU_B), .eq(Zero), .gt(GT), .lt(LT));

    Kill_Detection kill_detection (.OPCode(OP), .Zero(Zero), .GT(GT), .LT(LT), .kill(Kill));

    Stall_Detection stall_detection (.MEMRead_EX(MEMRead_EX), .SecondCycle(SecondCycle),
                                     .Ra_Needed(RaNeeded), .Rb_Needed(RbNeeded),
                                     .Rd_EX(Rd_EX), .Ra(Ra), .Rb(Rb), .stall(Stall));

    // RegWrite is suppressed while the fetch PC is 0 (as in the Logisim design)
    assign RegWrite_out = RegWrite & (PC_Fetch != 32'b0);

endmodule
