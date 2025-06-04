`include "../src/RegistersFile.v"
`include "../src/mux2x1.v"
`include "../src/mux4x1.v"
`include "../src/ALU_Comparator.v"
`include "../src/Forward.v"
`include "../src/ImmExtender.v"

module DecodeStage(
    
    input wire clk,
    input wire [31:0] instruction,
    input wire [31:0] NextPC_in,
    input wire SecondCycle,
    input wire RegSrc,
    input wire MemWrite_in,
    input wire MemRead_in,
    input wire ExtOp,
    input wire Stall_in,
    input wire [31:0] ReturnAddress_in,
    input wire [31:0] PC,
    input wire [3:0] RW,
    input wire [31:0] BusW,
    input wire [3:0] Rd_EX,
    input wire [3:0] Rd_MEM,
    input wire [3:0] Rd_WB,
    input wire [31:0] ALU_out,
    input wire [31:0] Data_out,
    input wire [31:0] WB_to_reg_data,
    input wire EX_WE,
    input wire MEMRead_EX,
    input wire MEM_WE,
    input wire [1:0] ALUSrc,
    input wire WB_WE,
    input wire [1:0] ALUop_in,
    input wire [1:0] RaNeeded,
    input wire [1:0] RbNeeded,
    input wire [1:0] WB_data_in,
    output wire [31:0] NextPC_out,
    output wire [3:0] Rd,
    output wire [1:0] WB_data,
    output wire RegWrite,
    output wire Stall,
    output wire MemWrite,
    output wire MemRead,
    output wire [31:0] BusB,
    output wire [1:0] ALUop,
    output wire [31:0] ALU_A,
    output wire [31:0] ALU_B,
    output wire [31:0] ReturnAddress,
    output wire Error,
    output wire GT,
    output wire LT,
    output wire EQ
);
    wire [5:0] OP;
    wire [3:0] Rdes, Rs, Rt;
    wire [13:0] Immediate;

    assign OP = instruction[31:26];
    assign Rdes = instruction[25:22];
    assign Rs = instruction[21:18];
    assign Rt = instruction[17:14];
    assign Immediate = instruction[13:0];

    wire [3:0] Rd_out, RdPlus1, Rb, Ra;


    assign Ra = Rs;
    assign RdPlus1 = Rdes + 4'b0001;


    mux2x1 #(4) mux_Rd (.a(Rdes), .b(RdPlus1), .sel(SecondCycle), .y(Rd_out));
    mux2x1 #(4) mux_Rb (.a(Rt), .b(Rd_out), .sel(RegSrc), .y(Rb));

    wire [31:0] Ext_wire, Ext_wire2 ,Ext_Imm;
    assign Ext_wire2 = Ext_wire + 32'b00000001;
    ImmExtender imm_ext (.Imm(Immediate), .extension_op(ExtOp), .ImmExt(Ext_wire));
    mux2x1 #(32) mux_ext (.a(Ext_wire), .b(Ext_wire2), .sel(SecondCycle), .y(Ext_Imm));

    wire [31:0] reg_BusA, reg_BusB;

    RegistersFile reg_file (
        .RA(Ra),
        .RB(Rb),
        .RW(RW),
        .RegWrite(RegWrite),
        .clk(clk),
        .BusW(BusW),
        .BusA(reg_BusA),
        .BusB(reg_BusB)
    );

    wire [1:0] sel1, sel2;

    Forward ForwardA (
        .Ra(Ra),
        .Rd_EX(Rd_EX),
        .Rd_MEM(Rd_MEM),
        .Rd_WB(Rd_WB),
        .EX_WE(EX_WE),
        .MEMRead_EX(MemRead_EX),
        .MEM_WE(MEM_WE),
        .WB_WE(WB_WE),
        .Forward(sel1)
    );

    Forward ForwardB (
        .Ra(Rb),
        .Rd_EX(Rd_EX),
        .Rd_MEM(Rd_MEM),
        .Rd_WB(Rd_WB),
        .EX_WE(EX_WE),
        .MEMRead_EX(MemRead_EX),
        .MEM_WE(MEM_WE),
        .WB_WE(WB_WE),
        .Forward(sel2)
    );

    wire [31:0] BusB_mux_out;
    mux4x1 #(32) BusB_mux (
        .a(reg_BusB),
        .b(Ext_Imm),
        .c(32'b0),
        .d(),
        .sel(ALUSrc),
        .y(BusB_mux_out)
    );

    wire [1:0] muxA_sel, muxB_sel;

    assign muxA_sel = RaNeeded & sel1;
    assign muxB_sel = RbNeeded & sel2;

    wire [31:0] reg_ALU_A, reg_ALU_B;
    mux4x1 #(32) muxA (
        .a(reg_BusA),
        .b(ALU_out),
        .c(Data_out),
        .d(WB_to_reg_data),
        .sel(muxA_sel),
        .y(reg_ALU_A)
    );

    mux4x1 #(32) muxB (
        .a(BusB_mux_out),
        .b(ALU_out),
        .c(Data_out),
        .d(WB_to_reg_data),
        .sel(muxB_sel),
        .y(reg_ALU_B)
    );
    
    wire reg_eq, reg_gt, reg_lt;
    ALU_Comparator alu_comp (
        .ALU_A(reg_ALU_A),
        .ALU_B(reg_ALU_B),
        .eq(reg_eq),
        .gt(reg_gt),
        .lt(reg_lt)
    );

    wire first_cycle, not_first_cycle;
    comparator #(32) comp (.a(PC), .b(32'b00000000), .eq(first_cycle), .gt(), .lt());
    not (first_cycle, not_first_cycle);



    assign NextPC_out = NextPC_in;
    assign Rd = Rd_out;
    assign WB_data = WB_data_in;
    assign RegWrite = not_first_cycle & RegWrite;
    assign Stall = Stall_in;
    assign MemWrite = MemWrite_in;
    assign MemRead = MemRead_in;
    assign BusB = reg_BusB;
    assign ALUop = ALUop_in;
    assign ALU_A = reg_ALU_A;
    assign ALU_B = reg_ALU_B;
    assign ReturnAddress = ReturnAddress_in;
    assign Error = Rd[0];
    assign GT = reg_gt;
    assign LT = reg_lt;
    assign EQ = reg_eq;


endmodule