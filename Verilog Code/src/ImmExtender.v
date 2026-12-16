// ImmExtender: 14-bit immediate -> 32 bits. extension_op = 1: sign extend, 0: zero extend.
module ImmExtender (
    input  [13:0] Imm,
    input         extension_op,
    output [31:0] ImmExt
);

    assign ImmExt = {{18{Imm[13] & extension_op}}, Imm};

endmodule
