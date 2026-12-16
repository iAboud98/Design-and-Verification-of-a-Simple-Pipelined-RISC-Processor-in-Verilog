// ID_EX pipeline register. Always loads; on a Stall the RegWrite / MemWrite /
// MemRead controls are cleared so a bubble enters the EX stage.
module ID_EX (
    input             clk,
    input             reset,
    input             Stall,
    input      [31:0] ReturnAddress_in,
    input      [3:0]  Rd_in,
    input      [1:0]  WB_data_in,
    input             RegWrite_in,
    input             MemWrite_in,
    input             MemRead_in,
    input      [31:0] BusB_in,
    input      [1:0]  ALUop_in,
    input      [31:0] ALU_A_in,
    input      [31:0] ALU_B_in,

    output reg [31:0] ALU_B_out,
    output reg [31:0] ALU_A_out,
    output reg [1:0]  ALUop_out,
    output reg [31:0] BusB_out,
    output reg        MemRead_out,
    output reg        MemWrite_out,
    output reg        RegWrite_out,
    output reg [1:0]  WB_data_out,
    output reg [3:0]  Rd_out,
    output reg [31:0] ReturnAddress_out,
    output reg        Stall_out
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            ALU_B_out         <= 32'b0;
            ALU_A_out         <= 32'b0;
            ALUop_out         <= 2'b0;
            BusB_out          <= 32'b0;
            MemRead_out       <= 1'b0;
            MemWrite_out      <= 1'b0;
            RegWrite_out      <= 1'b0;
            WB_data_out       <= 2'b0;
            Rd_out            <= 4'b0;
            ReturnAddress_out <= 32'b0;
            Stall_out         <= 1'b0;
        end else begin
            ALU_B_out         <= ALU_B_in;
            ALU_A_out         <= ALU_A_in;
            ALUop_out         <= ALUop_in;
            BusB_out          <= BusB_in;
            MemRead_out       <= MemRead_in  & ~Stall;
            MemWrite_out      <= MemWrite_in & ~Stall;
            RegWrite_out      <= RegWrite_in & ~Stall;
            WB_data_out       <= WB_data_in;
            Rd_out            <= Rd_in;
            ReturnAddress_out <= ReturnAddress_in;
            Stall_out         <= Stall;
        end
    end

endmodule
