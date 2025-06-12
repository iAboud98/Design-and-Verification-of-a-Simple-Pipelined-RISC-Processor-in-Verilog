module ID_EX(
    input  clk,
    input reset,
    input  Stall,
    input  [31:0] ReturnAddress_in,
    input  [3:0] Rd_in,
    input  [1:0] WB_data_in,
    input  RegWrite_in,
    input  MemWrite_in,
    input  MemRead_in,
    input  [31:0] BusB_in,
    input  [1:0] ALUop_in,
    input  [31:0] ALU_A_in,
    input  [31:0] ALU_B_in,

    output reg [31:0] ALU_B_out,
    output reg [31:0] ALU_A_out,
    output reg [1:0] ALUop_out,
    output reg [31:0] BusB_out,
    output reg MemRead_out,
    output reg MemWrite_out,
    output reg RegWrite_out,
    output reg [1:0] WB_data_out,
    output reg [3:0] Rd_out,
    output reg [31:0] ReturnAddress_out,
    output reg Stall_out
);  

    always @(*) begin
        if (reset) begin
            Stall_out = 1'd0;
            Rd_out = 4'd0;
            MemRead_out = 4'd0;
        end
    end

    always @(posedge clk) begin
        Stall_out <= Stall;
        ReturnAddress_out <= ReturnAddress_in;
        Rd_out <= Rd_in;
        WB_data_out <= WB_data_in;

        if (!Stall) begin
            RegWrite_out <= RegWrite_in;
            MemWrite_out <= MemWrite_in;
            MemRead_out <= MemRead_in;
        end

        BusB_out <= BusB_in;
        ALUop_out <= ALUop_in;
        ALU_A_out <= ALU_A_in;
        ALU_B_out <= ALU_B_in;

    end

endmodule
