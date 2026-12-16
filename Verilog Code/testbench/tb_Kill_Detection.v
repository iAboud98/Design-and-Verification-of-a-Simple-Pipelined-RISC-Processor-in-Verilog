// tb_Kill_Detection: self-checking test of taken-branch / jump detection.
`timescale 1ns/1ps
`include "src/Kill_Detection.v"

module tb_Kill_Detection;
    reg  [5:0] OP;
    reg  Zero, GT, LT;
    wire kill;
    integer errors = 0;

    Kill_Detection uut (.OPCode(OP), .Zero(Zero), .GT(GT), .LT(LT), .kill(kill));

    task check(input [5:0] op, input z, input g, input l, input exp);
        begin
            OP = op; Zero = z; GT = g; LT = l; #1;
            if (kill !== exp) begin
                errors = errors + 1;
                $display("FAIL: OP=%0d Z=%b GT=%b LT=%b -> kill=%b", op, z, g, l, kill);
            end
        end
    endtask

    initial begin
        check(10, 1, 0, 0, 1); check(10, 0, 1, 0, 0);   // BZ
        check(11, 0, 1, 0, 1); check(11, 0, 0, 1, 0);   // BGZ
        check(12, 0, 0, 1, 1); check(12, 1, 0, 0, 0);   // BLZ
        check(13, 0, 0, 0, 1);                          // JR
        check(14, 0, 0, 0, 1);                          // J
        check(15, 0, 0, 0, 1);                          // CLL
        check(1,  1, 1, 1, 0);                          // ADD
        check(63, 1, 0, 0, 0);                          // NOP
        if (errors == 0) $display("tb_Kill_Detection: PASS");
        else             $display("tb_Kill_Detection: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
