module IF_ID (
    input clk,
    input reset,
    input Delay,
    input [31:0] instruction_in,
    input [31:0] NextPC_in,
    output reg [31:0] instruction_out,
    output reg [31:0] NextPC_out
);

always @(posedge clk) begin
    if (reset) begin
        instruction_out <= 32'b0; 
        NextPC_out <= 32'b0;
    end else if (Delay) begin
        instruction_out <= instruction_out;
        NextPC_out <= NextPC_out;
    end else begin
        instruction_out <= instruction_in;
        NextPC_out <= NextPC_in;
    end
end

endmodule

