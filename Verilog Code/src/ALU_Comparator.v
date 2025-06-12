module ALU_Comparator (
    input signed [31:0] ALU_A,
    input signed [31:0] ALU_B,
    output reg eq,
    output reg gt,
    output reg lt
);

	always @(*) begin
		eq = 0;
		lt = 0;
		gt = 0;
		if (ALU_A == ALU_B)  eq <= 1;
	    else if (ALU_A > ALU_B)  gt <= 1;
	    else  lt <= 1;
	end
endmodule