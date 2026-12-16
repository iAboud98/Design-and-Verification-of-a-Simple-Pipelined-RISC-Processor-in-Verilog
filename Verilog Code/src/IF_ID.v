// IF_ID pipeline register. Holds its value while Delay (LDW/SDW first cycle).
// (A Stall is handled in the fetch stage by feeding the current IF/ID values back in.)
module IF_ID (
    input             clk,
    input             reset,
    input             Delay,
    input      [31:0] instruction_in,
    input      [31:0] NextPC_in,

    output reg [31:0] instruction_out,
    output reg [31:0] NextPC_out
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            instruction_out <= 32'b0;
            NextPC_out      <= 32'b0;
        end else if (!Delay) begin
            instruction_out <= instruction_in;
            NextPC_out      <= NextPC_in;
        end
    end

endmodule
