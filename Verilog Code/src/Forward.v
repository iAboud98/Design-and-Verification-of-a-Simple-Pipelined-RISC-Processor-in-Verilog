`include "../src/comparator.v"

module Forward (
    input wire [3:0] Ra,
    input wire [3:0] Rd_EX,
    input wire [3:0] Rd_MEM,
    input wire [3:0] Rd_WB,
    input wire EX_WE,
    input wire MEMRead_EX,
    input wire MEM_WE,
    input wire WB_WE,
    output wire [1:0] Forward
);

    wire w1, w2, w3, w4, w5, w6, w7;
    wire w8, w9, w10, w11, w12, w13, w14;

    comparator #(4) comp1 (.a(Ra), .b(Rd_EX), .eq(w1), .gt(), .lt());
    comparator #(4) comp2 (.a(Ra), .b(Rd_MEM), .eq(w4), .gt(), .lt());
    comparator #(4) comp3 (.a(Ra), .b(Rd_WB), .eq(w6), .gt(), .lt());

    not (w2, MEMRead_EX);
    not (w8, w3);
    not (w11, w5);

    and (w3, w1, EX_WE, w2);
    and (w5, w4, MEM_WE);
    and (w7, w6, WB_WE);
    and (w9, w8, w5);
    and (w10, w8, w7);
    and (w12, w11, w7);

    or (w13, w9, w10);
    or (w14, w3, w12);

    assign Forward[0] = w14;
    assign Forward[1] = w13;

endmodule
