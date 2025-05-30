`include "../src/Decoder.v"
`include "../src/Register.v"

// NOTE : if registers have not been written to, they will output X (Don't Care) values.

module RegistersFile(
    input  wire [3:0] RA,
    input  wire [3:0] RB,
    input  wire [3:0] RW,
    input  wire RegWrite,
    input  wire clk,
    input  wire [31:0] BusW,
    output wire [31:0] BusA,
    output wire [31:0] BusB
);

    wire [15:0] WW;
    wire [31:0] Reg_out[15:0];
    wire [15:0] Reg_enable;

    Decoder #(4, 16) D3 (.in(RW), .out(WW));

    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : reg_block
            assign Reg_enable[i] = RegWrite & WW[i];
            Register #(32) R (.clk(clk), .en(Reg_enable[i]), .d(BusW), .q(Reg_out[i]));
        end
    endgenerate

    assign BusA = Reg_out[RA]; //-> We don't have to implement a decoder ( RA is the address of the register )
    assign BusB = Reg_out[RB]; //-> We don't have to implement a decoder ( RB is the address of the register )

endmodule
