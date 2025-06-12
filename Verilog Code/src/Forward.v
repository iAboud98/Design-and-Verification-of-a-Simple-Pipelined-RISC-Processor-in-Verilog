// `include "../src/comparator.v"

module Forward (
    input  [3:0] Ra,
    input  [3:0] Rd_EX,
    input  [3:0] Rd_MEM,
    input  [3:0] Rd_WB,
    input  RegWrite_EX,
    input  MEMRead_EX,
    input  RegWrite_MEM,
    input  RegWrite_WB,
    
    output [1:0] Forward
);

    wire w1, w2, w3, w4, w5, w6, w7;
    wire w8, w9, w10, w11, w12, w13, w14;


    assign w1 = (Ra == Rd_EX);
    assign w4 = (Ra == Rd_MEM);
    assign w6 = (Ra == Rd_WB);

    assign w2 = ~MEMRead_EX;
    assign w8 = ~w3;
    assign w11 = ~w5;

    assign w3 = w1 & RegWrite_EX & w2; 
    assign w5 = w4 & RegWrite_MEM;
    assign w7 = w6 & RegWrite_WB;
    assign w9 = w8 & w5;
    assign w10 = w8 & w7;
    assign w12 = w11 & w7;

    assign w13 = w9 | w10;
    assign w14 = w3 | w12;

    assign Forward[0] = w14;
    assign Forward[1] = w13;

endmodule
