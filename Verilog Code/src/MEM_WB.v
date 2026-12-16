// MEM_WB pipeline register.
module MEM_WB (
    input             clk,
    input             reset,
    input             RegW_Mem,
    input      [3:0]  Rd_Mem,
    input      [31:0] Data_Mem,

    output reg        RegW_WB,
    output reg [3:0]  Rd_WB,
    output reg [31:0] Data_WB
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            RegW_WB <= 1'b0;
            Rd_WB   <= 4'd0;
            Data_WB <= 32'd0;
        end else begin
            RegW_WB <= RegW_Mem;
            Rd_WB   <= Rd_Mem;
            Data_WB <= Data_Mem;
        end
    end

endmodule
