`include "../src/Register.v"

module ID_EX(
    input wire clk,
    input wire Stall,
    input wire [31:0] ReturnAddress_in,
    input wire [3:0] Rd_in,
    input wire [1:0] WB_data_in,
    input wire RegWrite_in,
    input wire MemWrite_in,
    input wire MemRead_in,
    input wire [31:0] BusB_in,
    input wire [1:0] ALUop_in,
    input wire [31:0] ALU_A_in,
    input wire [31:0] ALU_B_in,
    output wire [31:0] ALU_B_out,
    output wire [31:0] ALU_A_out,
    output wire [1:0] ALUop_out,
    output wire [31:0] BusB_out,
    output wire MemRead_out,
    output wire MemWrite_out,
    output wire RegWrite_out,
    output wire [1:0] WB_data_out,
    output wire [3:0] Rd_out,
    output wire [31:0] ReturnAddress_out,
    output wire Stall_out
);

    wire Not_Stall;
    wire [2:0] Reg_in;
    assign Not_Stall = ~Stall;

    and (Reg_in[0], Not_Stall, RegWrite_in);
    and (Reg_in[1], Not_Stall, MemWrite_in);
    and (Reg_in[2], Not_Stall, MemRead_in);

    Register #(1) Stall_reg (.clk(clk), .en(1'b1), .d(Stall), .q(Stall_out));
    Register #(32) ReturnAddress_reg (.clk(clk), .en(1'b1), .d(ReturnAddress_in), .q(ReturnAddress_out));
    Register #(4) Rd_reg (.clk(clk), .en(1'b1), .d(Rd_in), .q(Rd_out));
    Register #(2) WB_data_reg (.clk(clk), .en(1'b1), .d(WB_data_in), .q(WB_data_out));
    Register #(1) RegWrite_reg (.clk(clk), .en(1'b1), .d(Reg_in[0]), .q(RegWrite_out));
    Register #(1) MemWrite_reg (.clk(clk), .en(1'b1), .d(Reg_in[1]), .q(MemWrite_out));
    Register #(1) MemRead_reg (.clk(clk), .en(1'b1), .d(Reg_in[2]), .q(MemRead_out));
    Register #(32) BusB_reg (.clk(clk), .en(1'b1), .d(BusB_in), .q(BusB_out));
    Register #(2) ALUop_reg (.clk(clk), .en(1'b1), .d(ALUop_in), .q(ALUop_out));
    Register #(32) ALU_A_reg (.clk(clk), .en(1'b1), .d(ALU_A_in), .q(ALU_A_out));
    Register #(32) ALU_B_reg (.clk(clk), .en(1'b1), .d(ALU_B_in), .q(ALU_B_out));

endmodule
