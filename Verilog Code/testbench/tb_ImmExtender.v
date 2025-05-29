`include "../src/ImmExtender.v"

`timescale 1ns / 1ps

module tb_ImmExtender;

    reg  [13:0] Imm;
    reg         extension_op;
    wire [31:0] ImmExt;
    wire signed [31:0] ImmExt_signed;

    assign ImmExt_signed = ImmExt;

    ImmExtender uut (
        .Imm(Imm),
        .extension_op(extension_op),
        .ImmExt(ImmExt)
    );

    initial begin
        $display("Time | op | Imm (bin)       | ImmExt (hex)      | ImmExt (signed)");
        $monitor("%4t | %b  | %014b | 0x%08h     | %0d", 
                 $time, extension_op, Imm, ImmExt, ImmExt_signed);

        // Unsigned test cases (extension_op = 0)
        extension_op = 0;

        Imm = 14'b00000000000000; #10; // 0
        Imm = 14'b00000000000001; #10; // 1
        Imm = 14'b00111111111111; #10; // 4095
        Imm = 14'b11111111111111; #10; // 16383

        // Signed test cases (extension_op = 1)
        extension_op = 1;

        Imm = 14'b00000000000000; #10; // 0
        Imm = 14'b00000000000001; #10; // +1
        Imm = 14'b01111111111111; #10; // +8191
        Imm = 14'b10000000000000; #10; // -8192
        Imm = 14'b11111111111111; #10; // -1

        $finish;
    end

endmodule
