`include "src/Control_Unit.v"
`include "src/ImmExtender.v"
`include "src/PC_Control.v"
`include "src/RegistersFile.v"
`include "src/Forward.v"
`include "src/ALU_Comparator.v"
`include "src/Kill_Detection.v"
`include "src/Stall_Detection.v"


module Decode_Stage(
    input  clk,
    input  reset,
    input  [31:0] instruction_in,
    input  [31:0] NextPC_in,
    input  Stall_EX,
    input  [3:0] Rd_WB,
    input  RegWrite_WB,
    input  [31:0] Data_WB,
    input  [3:0] Rd_EX,
    input  [3:0] Rd_MEM,
    input  RegWrite_EX,
    input  MEMRead_EX,
    input  RegWrite_MEM,
    input  [31:0] ALU_result_EX,
    input  [31:0] Data_MEM,
    input  [31:0] PC_Fetch,

    output reg [1:0] ALUop_out,
    output reg MemWrite_out,
    output reg MemRead_out,
    output reg [1:0] WBdata_out,
    output reg RegWrite_out,
    output reg [3:0] Rd_Decode,
    output reg [31:0] instruction_out,
    output     [31:0] NextPC_out,
    output reg [31:0] ALU_A,
    output reg [31:0] ALU_B,
    output reg [31:0] BusB,
    output     [31:0] ReturnAddress,
    output     Delay,
    output     Kill,
    output     Stall
);

    reg [31:0] instruction_internal;

    initial begin
        instruction_internal = 32'd0;  
    end

    always @(*) begin
        if (reset)
            instruction_internal = 32'd0;
        else
            instruction_internal = instruction_in;
    end


    wire [13:0] immediate;
    wire [3:0] Rt, Rs, Rd;
    wire [5:0] OP;

    assign OP = instruction_internal[31:26];
    assign Rd = instruction_internal[25:22];
    assign Rs = instruction_internal[21:18];
    assign Rt = instruction_internal[17:14];
    assign immediate = instruction_internal[13:0];


    wire Error = Rd[0];


    
    wire RegWrite, MemRead, MemWrite, RegSrc, clear, count, LDWSDW, secondCycle, ExtOp, delay;
    wire [1:0] ALUSrc, WBdata, ALUop, counterData, RA_needed, RB_needed;
    
    Control_Unit control_unit( .clk(clk), .reset(reset), .OP(OP), .Error(Error), .stall(Stall_EX),
                            .RegWrite(RegWrite), .MemRead(MemRead), .MemWrite(MemWrite),
                            .ALUSrc(ALUSrc), .RegSrc(RegSrc), .WBdata(WBdata), .ALUop(ALUop),
                            .ExtOp(ExtOp), .delay(delay), .validMemInst(LDWSDW), 
                            .secondCycle(secondCycle),.RA_needed(RA_needed), .RB_needed(RB_needed));

    

    wire [31:0] Extend_out;
    reg [31:0] Ext_Imm;
    ImmExtender imm_extender( .Imm(immediate), .extension_op(ExtOp), .ImmExt(Extend_out) );

    always @(*) begin
        if (secondCycle)
            Ext_Imm = Extend_out + 1;
        else
            Ext_Imm = Extend_out;
    end



    wire [3:0] RdPlus1 = Rd + 1;
    reg [3:0] mux1_out;
    reg [3:0] Ra, Rb;

    always @(*) begin
        if (secondCycle)
            mux1_out = RdPlus1;
        else
            mux1_out = Rd;

        if (RegSrc)
            Rb = mux1_out;
        else
            Rb = Rt;
        Ra = Rs;
        
    end

    wire [31:0] RegFile_out_A, RegFile_out_B;

    RegistersFile register_file( .RA(Ra), .RB(Rb), .RW(Rd_WB), .RegWrite(RegWrite_WB), .clk(clk),
                                .BusW(Data_WB), .BusA(RegFile_out_A), .BusB(RegFile_out_B));



    wire [1:0] sel1, sel2;

    Forward forwardA( .Ra(Ra), .Rd_EX(Rd_EX), .Rd_MEM(Rd_MEM), .Rd_WB(Rd_WB),
                    .RegWrite_EX(RegWrite_EX), .MEMRead_EX(MEMRead_EX), 
                    .RegWrite_MEM(RegWrite_MEM),.RegWrite_WB(RegWrite_WB), .Forward(sel1));

    Forward forwardB( .Ra(Rb), .Rd_EX(Rd_EX), .Rd_MEM(Rd_MEM), .Rd_WB(Rd_WB),
                    .RegWrite_EX(RegWrite_EX), .MEMRead_EX(MEMRead_EX), 
                    .RegWrite_MEM(RegWrite_MEM),.RegWrite_WB(RegWrite_WB), .Forward(sel2));



    reg [1:0] ALUA_sel, ALUB_sel;

    always @(*) begin
        ALUA_sel = sel1 & RA_needed;
        ALUB_sel = sel2 & RB_needed;

        if (ALUA_sel == 2'b00)
            ALU_A = RegFile_out_A;
        else if (ALUA_sel == 2'b01)
            ALU_A = ALU_result_EX;
        else if (ALUA_sel == 2'b10)
            ALU_A = Data_MEM;
        else
            ALU_A = Data_WB;

        if (ALUB_sel == 2'b00)
            BusB = RegFile_out_B;
        else if (ALUB_sel == 2'b01)
            BusB = ALU_result_EX;
        else if (ALUB_sel == 2'b10)
            BusB = Data_MEM;
        else
            BusB = Data_WB;

        if (ALUSrc == 2'b00)
            ALU_B = BusB;
        else if (ALUSrc == 2'b01)
            ALU_B = Ext_Imm;
        else if (ALUSrc == 2'b10)
            ALU_B = 32'b0;
    end

    wire zero, gt, lt;
    ALU_Comparator alu_comparator(.ALU_A(ALU_A), .ALU_B(ALU_B), .eq(zero), .gt(gt), .lt(lt));
    



    PC_Control pc_control ( .reset(reset), .PC(PC_Fetch), .BusA(RegFile_out_A), .Ext_Imm(Ext_Imm),
                            .Zero(zero), .Less(lt), .Greater(gt), .Delay(delay), .LDWSDW(LDWSDW),
                            .NextPC(NextPC_out), .ReturnAddress(ReturnAddress), .OP(OP));
    

    Kill_Detection kill_detection (.OPCode(OP), .Zero(zero), .GT(gt), .LT(lt), .kill(Kill));
    


    Stall_Detection stall_detection (.MEMRead_EX(MEMRead_EX), .SecondCycle(secondCycle), 
                                    .Ra_Needed(RA_needed), .Rb_Needed(RB_needed),
                                    .Rd_EX(Rd_EX), .Ra(Ra), .Rb(Rb), .stall(Stall));


    assign Delay = delay;

    always @(*) begin

        if (reset) begin
            instruction_out = 32'd0;
        end else begin
            instruction_out = instruction_internal;
            Rd_Decode       = (secondCycle ? RdPlus1 : Rd);
            RegWrite_out    = RegWrite & (PC_Fetch != 32'b0);
            WBdata_out      = WBdata;
            MemWrite_out    = MemWrite;
            MemRead_out     = MemRead;
            ALUop_out       = ALUop;
        end
    end


endmodule