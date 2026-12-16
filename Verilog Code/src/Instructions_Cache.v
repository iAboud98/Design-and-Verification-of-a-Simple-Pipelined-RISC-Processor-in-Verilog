// Instructions_Cache: 64K x 32-bit instruction ROM (word addressed).
// Loaded from INIT_FILE, or from the file given with +prog=<file>.
module Instructions_Cache #(
    parameter INIT_FILE = "data/Instructions.dat"
) (
    input  [15:0] address,
    output [31:0] inst
);

    reg [31:0] ROM [0:65535];
    reg [8*256-1:0] file_name;

    integer i;
    initial begin
        for (i = 0; i < 65536; i = i + 1)
            ROM[i] = 32'b0;
        if (!$value$plusargs("prog=%s", file_name))
            file_name = INIT_FILE;
        $readmemh(file_name, ROM);
    end

    assign inst = ROM[address];

endmodule
