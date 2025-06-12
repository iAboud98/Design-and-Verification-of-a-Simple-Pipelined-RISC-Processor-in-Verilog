`include "src/Instructions_Cache.v"
// `timescale 1ns / 1ps

module Fetch_Stage(
    input clk,
    input reset,
    input [31:0] NextPC_in,
    input [31:0] instruction_in,
    input Stall_in,
    input Kill_in,

    output [31:0] instruction_out,
    output [31:0] NextPC_out
);

    wire [31:0] cache_output;
    reg [31:0] CurrentPC;

    always @(*) begin
        if (reset)
            CurrentPC = 32'd0;
    end

    Instructions_Cache icache (.address(CurrentPC[15:0]), .inst(cache_output));

    wire [31:0] kill_mux_out;
    assign kill_mux_out = Kill_in ? 32'hfc000000 : cache_output;
    assign instruction_out = Stall_in ? instruction_in : kill_mux_out;
    assign NextPC_out = NextPC_in;

    always @(posedge clk) begin

        CurrentPC <= NextPC_in;

    end

endmodule