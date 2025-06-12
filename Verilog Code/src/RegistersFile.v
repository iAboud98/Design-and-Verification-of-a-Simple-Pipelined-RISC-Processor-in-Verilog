module RegistersFile(
    input [3:0] RA,
    input [3:0] RB,
    input [3:0] RW,
    input RegWrite,
    input clk,
    input [31:0] BusW,

    output      [31:0] BusA,
    output      [31:0] BusB
);

	reg [31:0] registers [14:0];

	integer j;
    initial begin
    for (j = 0; j < 15; j = j + 1)
        registers[j] = 32'h00000000;
    end

    always @(posedge clk) begin
        if (RegWrite && RW < 14) begin
            registers[RW] <= BusW;
        end
    end
	
    assign BusA = registers[RA];
    assign BusB = registers[RB];

endmodule