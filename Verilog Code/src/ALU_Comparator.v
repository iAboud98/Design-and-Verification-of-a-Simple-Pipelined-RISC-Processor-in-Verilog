// ALU_Comparator: signed compare of the decode-stage operands (used for branches).
module ALU_Comparator (
    input  signed [31:0] ALU_A,
    input  signed [31:0] ALU_B,
    output               eq,
    output               gt,
    output               lt
);

    assign eq = (ALU_A == ALU_B);
    assign gt = (ALU_A >  ALU_B);
    assign lt = (ALU_A <  ALU_B);

endmodule
