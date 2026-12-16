// `include "../src/Instructions_Cache.v"
// `include "../src/PC_Control.v"
`include "src/Instructions_Cache.v"
`include "src/PC_Control.v"


module Fetch_Stage(
    input        clk,
    input        reset,
    input [5:0]  OP,
    input        Zero, 
    input        LT, 
    input        GT,
    input        Delay,
    input        LDW_SDW,
    // input [31:0] PC,
    input [31:0] BusA,
    input [31:0] Ext_Imm,
    input        Stall,
    input        Kill,
    input [31:0] NextPC_IFID,
    input [31:0] Instruction_IFID,

    output [31:0] Instruction,
    output [31:0] NextPC, 
    output [31:0] Return_Address,
    output [31:0] PC_Fetch
);

    reg [31:0] PC;
    wire [31:0] NextPC_Control;


    PC_Control pc_control (
        .reset(reset),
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

    wire [31:0] NPC;

    assign NPC = (Stall == 1'b0) ? NextPC_Control : NextPC_IFID;

    always @(posedge clk or posedge reset) begin
        if (reset)
            PC <= 32'b0;
        else
            PC <= NPC;
    end

    wire [15:0] Address;
    assign Address = PC[15:0];

    wire [31:0] inst;

    Instructions_Cache inst_cache (.address(Address), .inst(inst));

    wire [31:0] mux1_out;

    assign mux1_out = (Kill == 1'b0) ? inst : 32'hfc000000;

    assign Instruction = (Stall == 1'b0) ? mux1_out : Instruction_IFID;
    
    assign NextPC = NPC;

    assign PC_Fetch = PC;
    
    // always @(posedge clk or reset) begin
    //     $strobe("Cycle @ %0t: PC = %h | NPC = %h | Inst = %h", $time, PC_Fetch, NextPC, Instruction);
    // end

    // initial begin
    //     $strobe("\nTime: %4t | Instruction = 0x%08h | Binary = %032b", 
    //             $time, Instruction, Instruction);
    //     $strobe("\n          | Stall = %b | Delay = %b | Kill = %b", 
    //             Stall, Delay, Kill);
    //     $strobe("\n          | mux1_out = 0x%08h", 
    //             mux1_out);
    // end

    // always @(posedge clk) begin
    //     $strobe("\nTime: %4t | Instruction = 0x%08h | Binary = %032b", 
    //             $time, Instruction, Instruction);
    // end


endmodule