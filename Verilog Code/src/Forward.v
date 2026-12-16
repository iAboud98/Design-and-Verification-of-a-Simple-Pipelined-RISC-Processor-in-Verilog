// Forward: selects the source of one decode operand.
//   00 = register file, 01 = EX ALU result, 10 = MEM stage data, 11 = WB data
// The nearest stage wins. A load in EX is not forwarded (Stall_Detection
// stalls instead).
module Forward (
    input  [3:0] Ra,
    input  [3:0] Rd_EX,
    input  [3:0] Rd_MEM,
    input  [3:0] Rd_WB,
    input        RegWrite_EX,
    input        MEMRead_EX,
    input        RegWrite_MEM,
    input        RegWrite_WB,

    output [1:0] Forward
);

    wire hit_EX  = (Ra == Rd_EX)  & RegWrite_EX & ~MEMRead_EX;
    wire hit_MEM = (Ra == Rd_MEM) & RegWrite_MEM;
    wire hit_WB  = (Ra == Rd_WB)  & RegWrite_WB;

    assign Forward[0] = hit_EX | (~hit_MEM & hit_WB);
    assign Forward[1] = ~hit_EX & (hit_MEM | hit_WB);

endmodule
