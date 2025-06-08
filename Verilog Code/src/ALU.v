module ALU(
    input signed [31:0] A, B,
    input signed [1:0] ALUop,
    output reg signed [31:0] OUT,
    output reg signed Z,
    output reg signed LT,
    output reg signed GT
);

    always @(*) begin
        // Default outputs to 0 at the start of each evaluation
        OUT = 0;
        Z = 0;
        LT = 0;
        GT = 0;

        case (ALUop)
        2'b00: OUT = A | B;      // OR
        2'b01: OUT = A + B;      // ADD
        2'b10: OUT = A - B;      // SUB
        2'b11: begin             // CMP (comparison)
            if (A == B)
            OUT = 0;
            else if (A > B)
            OUT = 1;
            else
            OUT = -1;           // 0xFFFFFFFF (signed -1)
        end
        endcase

        if (A == B)
        Z = 1;
        else if (A > B)
        GT = 1;
        else
        LT = 1;
    end
endmodule
