// Fetch stage: PC register, next-PC logic and instruction fetch.
//   Stall: PC and IF/ID are reloaded with the values already in IF/ID.
//   Kill : the fetched instruction is replaced by a NOP (0xFC000000).
module Fetch_Stage (
    input         clk,
    input         reset,
    input  [5:0]  OP,
    input         Zero,
    input         LT,
    input         GT,
    input         Delay,
    input         LDW_SDW,
    input  [31:0] BusA,
    input  [31:0] Ext_Imm,
    input         Stall,
    input         Kill,
    input  [31:0] NextPC_IFID,
    input  [31:0] Instruction_IFID,

    output [31:0] Instruction,
    output [31:0] NextPC,
    output [31:0] Return_Address,
    output [31:0] PC_Fetch
);

    localparam [31:0] NOP = 32'hFC000000;

    reg  [31:0] PC;
    wire [31:0] NextPC_Control;
    wire [31:0] inst;

    PC_Control pc_control (
        .PC(PC),
        .BusA(BusA),
        .Ext_Imm(Ext_Imm),
        .OP(OP),
        .Zero(Zero),
        .Less(LT),
        .Greater(GT),
        .Delay(Delay),
        .LDWSDW(LDW_SDW),
        .NextPC(NextPC_Control),
        .ReturnAddress(Return_Address)
    );

    assign NextPC = Stall ? NextPC_IFID : NextPC_Control;

    always @(posedge clk or posedge reset) begin
        if (reset) PC <= 32'b0;
        else       PC <= NextPC;
    end

    Instructions_Cache inst_cache (.address(PC[15:0]), .inst(inst));

    assign Instruction = Stall ? Instruction_IFID : (Kill ? NOP : inst);
    assign PC_Fetch    = PC;

endmodule
