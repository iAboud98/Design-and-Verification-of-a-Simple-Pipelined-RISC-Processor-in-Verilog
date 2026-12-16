// tb_Forward: self-checking test of the forwarding priority (EX > MEM > WB, no load forwarding from EX).
`timescale 1ns/1ps
`include "src/Forward.v"

module tb_Forward;
    reg  [3:0] Ra, Rd_EX, Rd_MEM, Rd_WB;
    reg  RegWrite_EX, MEMRead_EX, RegWrite_MEM, RegWrite_WB;
    wire [1:0] F;
    integer errors = 0;

    Forward uut (.Ra(Ra), .Rd_EX(Rd_EX), .Rd_MEM(Rd_MEM), .Rd_WB(Rd_WB),
                 .RegWrite_EX(RegWrite_EX), .MEMRead_EX(MEMRead_EX),
                 .RegWrite_MEM(RegWrite_MEM), .RegWrite_WB(RegWrite_WB), .Forward(F));

    task check(input [3:0] ra, input [3:0] ex, input [3:0] mem, input [3:0] wb,
               input rwex, input mrex, input rwmem, input rwwb, input [1:0] exp);
        begin
            Ra = ra; Rd_EX = ex; Rd_MEM = mem; Rd_WB = wb;
            RegWrite_EX = rwex; MEMRead_EX = mrex; RegWrite_MEM = rwmem; RegWrite_WB = rwwb; #1;
            if (F !== exp) begin
                errors = errors + 1;
                $display("FAIL: Ra=%0d EX=%0d MEM=%0d WB=%0d -> %b (expected %b)", ra, ex, mem, wb, F, exp);
            end
        end
    endtask

    initial begin
        check(3, 1, 2, 4, 1, 0, 1, 1, 2'b00);   // no match
        check(3, 3, 3, 3, 1, 0, 1, 1, 2'b01);   // EX wins
        check(3, 3, 3, 3, 1, 1, 1, 1, 2'b10);   // load in EX -> MEM
        check(3, 1, 3, 3, 1, 0, 1, 1, 2'b10);   // MEM beats WB
        check(3, 1, 2, 3, 1, 0, 1, 1, 2'b11);   // WB
        check(3, 3, 2, 4, 0, 0, 1, 1, 2'b00);   // EX not writing
        if (errors == 0) $display("tb_Forward: PASS");
        else             $display("tb_Forward: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
