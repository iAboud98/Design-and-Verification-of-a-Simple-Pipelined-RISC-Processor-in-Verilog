module WriteBack_Stage (
    input wire RegWrite_WB_in,
    input wire [31:0] Data_WB_in,
    input wire [3:0] Rd_WB_in,

    output reg RegWrite_WB_out,
    output reg [31:0] Data_WB_out,
    output reg [3:0] Rd_WB_out
);

    always @(*) begin
        RegWrite_WB_out = RegWrite_WB_in;
        Data_WB_out = Data_WB_in;
        Rd_WB_out = Rd_WB_in;
    end

endmodule