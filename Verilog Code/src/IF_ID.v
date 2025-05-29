`include "../src/Register.v"

module IF_ID(
    input wire clk,
    input wire Delay,
    input wire [31:0] instruction_in,
    input wire [31:0] NextPC_in,
    output wire [31:0] NextPC_out,
    output wire [31:0] instruction_out
);

    wire Not_Delay;
    assign Not_Delay = ~Delay;

    Register #(32) instruction_reg (.clk(clk), .en(Not_Delay), .d(instruction_in), .q(instruction_out));
    Register #(32) NextPC_reg (.clk(clk), .en(Not_Delay), .d(NextPC_in), .q(NextPC_out));

endmodule
