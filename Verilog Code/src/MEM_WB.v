module MEM_WB(
    input clk, RegW_Mem,
    input [3:0] Rd_Mem,
    input [31:0] Data_Mem,
    output reg RegW_WB,
    output reg [3:0] Rd_WB,
    output reg [31:0] Data_WB
);

    always @(posedge clk) begin

        RegW_WB = RegW_Mem;
        Rd_WB = Rd_Mem;
        Data_WB = Data_Mem;
    end
    
endmodule