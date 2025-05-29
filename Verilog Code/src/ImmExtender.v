module ImmExtender (
    input wire [13:0] Imm,
    input wire extension_op, 
    output wire [31:0] ImmExt
);

    wire [31:0] signed_ext   = {{18{Imm[13]}}, Imm};  
    wire [31:0] unsigned_ext = {18'b0, Imm};

    assign ImmExt = extension_op ? signed_ext : unsigned_ext;

endmodule
