module Kill_Detection(
    input reset,
    input [5:0] OPCode,
    input Zero, GT, LT,
    output reg kill
);

    always @(*) begin
        if (reset) begin
            kill = 1'b0;
        end else begin
            kill = 1'b0;

            if (OPCode == 6'b001111) kill = 1'b1;
            else if (OPCode == 6'b001110) kill = 1'b1;
            else if (OPCode == 6'b001101) kill = 1'b1;
            else if (OPCode == 6'b001100 && LT) kill = 1'b1;
            else if (OPCode == 6'b001011 && GT) kill = 1'b1;
            else if (OPCode == 6'b001010 && Zero) kill = 1'b1;
        end
    end

endmodule

