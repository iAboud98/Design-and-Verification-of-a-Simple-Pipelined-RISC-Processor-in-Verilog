// RegistersFile: R0..R14 (32-bit), written on the rising clock edge.
// R15 has no storage in the Logisim design, so reading it gives a floating bus (z).
module RegistersFile (
    input         clk,
    input         reset,
    input  [3:0]  RA,
    input  [3:0]  RB,
    input  [3:0]  RW,
    input         RegWrite,
    input  [31:0] BusW,

    output [31:0] BusA,
    output [31:0] BusB
);

    reg [31:0] registers [0:14];

    integer j;
    initial begin
        for (j = 0; j < 15; j = j + 1)
            registers[j] = 32'h00000000;
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (j = 0; j < 15; j = j + 1)
                registers[j] <= 32'h00000000;
        end else if (RegWrite && RW != 4'd15) begin
            registers[RW] <= BusW;
        end
    end

    assign BusA = (RA == 4'd15) ? 32'bz : registers[RA];
    assign BusB = (RB == 4'd15) ? 32'bz : registers[RB];

endmodule
