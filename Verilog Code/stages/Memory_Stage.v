// Memory stage: data memory and the write-back data select.
//   WBdata: 00 = memory data, 01 = ALU result, 10 = return address (CLL)
module Memory_Stage (
    input         clk,
    input  [31:0] BusB,
    input         MemWrite,
    input         MemRead,
    input  [1:0]  WBdata,
    input  [31:0] ALU_Result,
    input  [31:0] ReturnAddress,

    output [31:0] Data
);

    wire [31:0] Memory_Data;

    Memory memory (
        .clk(clk),
        .MemW(MemWrite),
        .MemR(MemRead),
        .address(ALU_Result[15:0]),
        .Data_in(BusB),
        .Data_out(Memory_Data)
    );

    assign Data = (WBdata == 2'b00) ? Memory_Data :
                  (WBdata == 2'b01) ? ALU_Result :
                  (WBdata == 2'b10) ? ReturnAddress : 32'bz;

endmodule
