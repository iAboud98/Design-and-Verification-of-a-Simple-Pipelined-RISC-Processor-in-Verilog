// ALU: 00 = OR, 01 = ADD, 10 = SUB, 11 = CMP (0 if A==B, -1 if A<B, 1 if A>B, signed).
module ALU (
    input  signed [31:0] A,
    input  signed [31:0] B,
    input         [1:0]  ALUop,
    output reg    [31:0] OUT,
    output               Z,
    output               LT,
    output               GT
);

    assign Z  = (A == B);
    assign LT = (A <  B);
    assign GT = (A >  B);

    always @(*) begin
        case (ALUop)
            2'b00: OUT = A | B;
            2'b01: OUT = A + B;
            2'b10: OUT = A - B;
            2'b11: OUT = Z ? 32'd0 : (LT ? 32'hFFFFFFFF : 32'd1);
        endcase
    end

endmodule
