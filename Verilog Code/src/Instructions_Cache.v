module Instructions_Cache (
    input [15:0] address,
    output reg [31:0] inst
);

    reg [31:0] ROM [0:65535];

    integer i;
    initial begin
        $readmemh("../src/instructions.dat", ROM, 0, 21);
        for (i = 22; i < 65536; i = i + 1) begin
            ROM[i] = 32'b0;
        end
    end

    always @(*) begin
        inst = ROM[address];
    end

endmodule
