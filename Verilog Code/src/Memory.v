// Memory: 64K x 32-bit data RAM (word addressed).
// Write on the rising clock edge when MemW; read is combinational when MemR
// (output floats otherwise, like the Logisim RAM's OE).
// Loaded from INIT_FILE, or from the file given with +data=<file>.
module Memory #(
    parameter INIT_FILE = "data/DataFile.dat"
) (
    input         clk,
    input         MemW,
    input         MemR,
    input  [15:0] address,
    input  [31:0] Data_in,
    output [31:0] Data_out
);

    reg [31:0] RAM [0:65535];
    reg [8*256-1:0] file_name;

    integer i;
    initial begin
        for (i = 0; i < 65536; i = i + 1)
            RAM[i] = 32'h00000000;
        if (!$value$plusargs("data=%s", file_name))
            file_name = INIT_FILE;
        $readmemh(file_name, RAM);
    end

    assign Data_out = MemR ? RAM[address] : 32'bz;

    always @(posedge clk) begin
        if (MemW)
            RAM[address] <= Data_in;
    end

endmodule
