module EX_MEM(

    input clk, RegW_EX, MemWrite_EX, MemRead_EX, reset,
    input [1:0] WBdata_EX,
    input [3:0] Rd_EX,
    input [31:0] ReturnAddress_EX, BusB_EX, Result_EX,

    output reg [31:0] ReturnAddress_Mem, BusB_Mem, Result_Mem,
    output reg [3:0] Rd_MEM,
    output reg [1:0] WBdata_Mem,
    output reg RegW_Mem, MemWrite_Mem, MemRead_Mem

);
    always @(posedge clk) begin
        if (reset) begin
            ReturnAddress_Mem <= 32'd0;
            BusB_Mem <= 32'd0;
            Result_Mem <= 32'd0;
            Rd_MEM <= 4'd0;
            RegW_Mem <= 1'b0;
            WBdata_Mem <= 2'b00;
            MemWrite_Mem <= 1'b0;
            MemRead_Mem <= 1'b0;
        end else begin
            ReturnAddress_Mem <= ReturnAddress_EX;
            BusB_Mem <= BusB_EX;
            Result_Mem <= Result_EX;
            Rd_MEM <= Rd_EX;
            WBdata_Mem <= WBdata_EX;
            RegW_Mem <= RegW_EX;
            MemWrite_Mem <= MemWrite_EX;
            MemRead_Mem <= MemRead_EX;
        end
    end

endmodule
