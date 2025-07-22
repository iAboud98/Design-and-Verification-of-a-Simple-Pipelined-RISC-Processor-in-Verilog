`include "src/Control_Unit.v"
`include "src/ImmExtender.v"
`include "src/RegistersFile.v"
`include "src/Forward.v"
`include "src/ALU_Comparator.v"
`include "src/Kill_Detection.v"
`include "src/Stall_Detection.v"

// `include "../src/Control_Unit.v"
// `include "../src/ImmExtender.v"
// `include "../src/RegistersFile.v"
// `include "../src/Forward.v"
// `include "../src/ALU_Comparator.v"
// `include "../src/Kill_Detection.v"
// `include "../src/Stall_Detection.v"


module Decode_Stage(

    input  clk,
    input  reset,
    input  [31:0] instruction_in,
    input  [31:0] PC_Fetch,
    input  RegWrite_WB, RegWrite_EX, RegWrite_MEM,
    input  [3:0] Rd_WB, Rd_EX, Rd_MEM,
    input  [31:0] Data_WB, Data_MEM,
    input  MEMRead_EX,
    input  Stall_EX,
    input  [31:0] ALU_result_EX,
    

    output     [1:0] ALUop_out,
    output     LDWSDW,
    output     MemWrite_out,
    output     [31:0] Ext_Imm,
    output     MemRead_out,
    output     [1:0] WBdata_out,
    output     RegWrite_out,
    output     [3:0] Rd_Decode,
    output     [31:0] ALU_A,
    output     [31:0] ALU_B,
    output     [31:0] BusB,
    output     Zero, LT, GT,
    output     [5:0] OP,
    output     [31:0] BusA,
    output     Delay,
    output     Kill,
    output     Stall 
);  

    wire [13:0] imm = instruction_in[13:0];
    wire [3:0] Rt = instruction_in[17:14];
    wire [3:0] Rs = instruction_in[21:18];
    wire [3:0] Rd = instruction_in[25:22];
    assign OP = instruction_in[31:26];

    wire Error = Rd[0];

    wire RegWrite, MemRead, MemWrite, RegSrc, ExtOp, secondCycle;
    wire [1:0] ALUSrc, WBdata, AlUop, RaNeeded, RbNeeded;

    Control_Unit control_unit( .clk(clk), .reset(reset), .OP(OP), .Error(Error), .stall(Stall_EX),
                        .RegWrite(RegWrite), .MemRead(MemRead_out), .MemWrite(MemWrite_out),
                        .ALUSrc(ALUSrc), .RegSrc(RegSrc), .WBdata(WBdata_out), .ALUop(ALUop_out),
                        .ExtOp(ExtOp), .delay(Delay), .LDWSDW(LDWSDW), 
                        .secondCycle(secondCycle),.RA_needed(RaNeeded), .RB_needed(RbNeeded));

    wire [31:0] Extend_out;
    ImmExtender imm_extender( .Imm(imm), .extension_op(ExtOp), .ImmExt(Extend_out) );
    
    assign Ext_Imm = secondCycle ? (Extend_out + 1) : Extend_out;

    wire [3:0] mux1_out;
    wire [3:0] Ra, Rb;

    assign mux1_out = secondCycle ? (Rd + 1) : Rd;

    assign Ra = Rs;
    assign Rb = RegSrc ? mux1_out : Rt;  

    wire [31:0] RegFile_out_B;

    RegistersFile register_file( .RA(Ra), .RB(Rb), .RW(Rd_WB), .RegWrite(RegWrite_WB), .clk(clk),
                                .BusW(Data_WB), .BusA(BusA), .BusB(RegFile_out_B));

    
    wire [1:0] sel1, sel2;

    Forward forwardA( .Ra(Ra), .Rd_EX(Rd_EX), .Rd_MEM(Rd_MEM), .Rd_WB(Rd_WB),
                    .RegWrite_EX(RegWrite_EX), .MEMRead_EX(MEMRead_EX), 
                    .RegWrite_MEM(RegWrite_MEM),.RegWrite_WB(RegWrite_WB), .Forward(sel1));

    Forward forwardB( .Ra(Rb), .Rd_EX(Rd_EX), .Rd_MEM(Rd_MEM), .Rd_WB(Rd_WB),
                    .RegWrite_EX(RegWrite_EX), .MEMRead_EX(MEMRead_EX), 
                    .RegWrite_MEM(RegWrite_MEM),.RegWrite_WB(RegWrite_WB), .Forward(sel2));
    
    
    wire [1:0] ALUA_sel = sel1 & RaNeeded;
    wire [1:0] ALUB_sel = sel2 & RbNeeded;

    assign ALU_A =  (ALUA_sel == 2'b00) ? BusA :
                    (ALUA_sel == 2'b01) ? ALU_result_EX :
                    (ALUA_sel == 2'b10) ? Data_MEM : Data_WB;

    assign BusB = (ALUB_sel == 2'b00) ? RegFile_out_B :
                  (ALUB_sel == 2'b01) ? ALU_result_EX :
                  (ALUB_sel == 2'b10) ? Data_MEM : Data_WB;

    assign ALU_B =  (ALUSrc == 2'b00) ? BusB :
                    (ALUSrc == 2'b01) ? Ext_Imm : 32'b0;

    ALU_Comparator alu_comparator(.ALU_A(ALU_A), .ALU_B(ALU_B), .eq(Zero), .gt(GT), .lt(LT));

    Kill_Detection kill_detection (.reset(reset), .OPCode(OP), .Zero(Zero), .GT(GT), .LT(LT), .kill(Kill));

    Stall_Detection stall_detection (.MEMRead_EX(MEMRead_EX), .SecondCycle(secondCycle), 
                                    .Ra_Needed(RaNeeded), .Rb_Needed(RbNeeded),
                                    .Rd_EX(Rd_EX), .Ra(Ra), .Rb(Rb), .stall(Stall));

    assign RegWrite_out = RegWrite & (PC_Fetch != 32'b0);
    assign Rd_Decode = secondCycle ? (Rd + 1) : Rd;

    // always @(posedge clk) begin
    //     $strobe("\nTime: %4t | Stall Detection Inputs & Output", $time);

    //     $strobe("    MEMRead_EX = %b | SecondCycle = %b", MEMRead_EX, secondCycle);
    //     $strobe("    Ra_Needed = %02b | Rb_Needed = %02b", RaNeeded, RbNeeded);
    //     $strobe("    Rd_EX = %01h | Ra = %01h | Rb = %01h", Rd_EX, Ra, Rb);
    //     $strobe("    Stall = %b", Stall);
    // end



//     initial begin
//     // Wait for reset deassertion if needed or just print at time 0
//     #0;  // at time 0

//     $strobe("\nTime: %4t | Instruction = 0x%08h | Binary = %032b", 
//              $time, instruction_in, instruction_in);

//     $strobe("            | OP: %02h | Rd: %01h | RegWrite: %b | MemRead: %b | MemWrite: %b |",
//             OP, Rd_Decode, RegWrite_out, MemRead_out, MemWrite_out);
    
//     $strobe("            | ALUop: %02b | WBdata: %02b | Delay: %b | Kill: %b | Stall: %b |",
//             ALUop_out, WBdata_out, Delay, Kill, Stall);

//     $strobe("            | ExtImm: %08h | ALU_A: %08h | ALU_B: %08h | BusB: %08h |",
//             Ext_Imm, ALU_A, ALU_B, BusB);
    
//     $strobe("            | BusA: %08h | Zero: %b | LT: %b | GT: %b", 
//             BusA, Zero, LT, GT);
// end

// always @(posedge clk) begin
//         if ($time == 25) begin 
//                 $strobe("\nTime: %4t | Instruction = 0x%08h | Binary = %032b", 
//                         $time, instruction_in, instruction_in);

//                 $strobe("            | OP: %02h | Rd: %01h | RegWrite: %b | MemRead: %b | MemWrite: %b |",
//                         OP, Rd_Decode, RegWrite_out, MemRead_out, MemWrite_out);
                
//                 $strobe("            | ALUop: %02b | WBdata: %02b | Delay: %b | Kill: %b | Stall: %b |",
//                         ALUop_out, WBdata_out, Delay, Kill, Stall);

//                 $strobe("            | ExtImm: %08h | ALU_A: %08h | ALU_B: %08h | BusB: %08h |",
//                         Ext_Imm, ALU_A, ALU_B, BusB);
                
//                 $strobe("            | BusA: %08h | Zero: %b | LT: %b | GT: %b", 
//                         BusA, Zero, LT, GT);
//         end
// end

endmodule