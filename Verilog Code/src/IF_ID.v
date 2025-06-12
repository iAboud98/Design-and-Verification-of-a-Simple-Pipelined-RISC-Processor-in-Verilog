module IF_ID(
    input  clk,
    input reset,
    input  Delay,
    input  [31:0] instruction_in,
    // input  [31:0] NextPC_in,
    
    output  reg [31:0] instruction_out
    // output  reg [31:0] NextPC_out
);

    always @(*) begin
        if (reset) begin
            instruction_out = 32'd0;
            // NextPC_out = 32'd0;
        end
    end

    always @(posedge clk) begin
        if (!Delay) begin
            instruction_out <= instruction_in;
            // NextPC_out <= NextPC_in;
        end

    end


endmodule
