// tb_ID_EX: self-checking test of the ID/EX register (always loads; Stall clears
// RegWrite/MemWrite/MemRead to insert a bubble).
`timescale 1ns/1ps
`include "src/ID_EX.v"

module tb_ID_EX;
    reg  clk = 0, reset = 1, Stall = 0;
    reg  [31:0] RA_in = 0, BusB_in = 0, A_in = 0, B_in = 0;
    reg  [3:0]  Rd_in = 0;
    reg  [1:0]  WB_in = 0, ALUop_in = 0;
    reg  RegW_in = 0, MemW_in = 0, MemR_in = 0;
    wire [31:0] A_out, B_out, BusB_out, RA_out;
    wire [1:0]  ALUop_out, WB_out;
    wire [3:0]  Rd_out;
    wire MemR_out, MemW_out, RegW_out, Stall_out;
    integer errors = 0;

    ID_EX uut (.clk(clk), .reset(reset), .Stall(Stall),
               .ReturnAddress_in(RA_in), .Rd_in(Rd_in), .WB_data_in(WB_in),
               .RegWrite_in(RegW_in), .MemWrite_in(MemW_in), .MemRead_in(MemR_in),
               .BusB_in(BusB_in), .ALUop_in(ALUop_in), .ALU_A_in(A_in), .ALU_B_in(B_in),
               .ALU_B_out(B_out), .ALU_A_out(A_out), .ALUop_out(ALUop_out),
               .BusB_out(BusB_out), .MemRead_out(MemR_out), .MemWrite_out(MemW_out),
               .RegWrite_out(RegW_out), .WB_data_out(WB_out), .Rd_out(Rd_out),
               .ReturnAddress_out(RA_out), .Stall_out(Stall_out));

    always #5 clk = ~clk;

    task check(input [31:0] a, input [3:0] rd, input rw, input mw, input mr, input st);
        begin
            if (A_out !== a || Rd_out !== rd || {RegW_out, MemW_out, MemR_out, Stall_out} !== {rw, mw, mr, st}) begin
                errors = errors + 1;
                $display("FAIL at %0t: A=%h Rd=%0d RW=%b MW=%b MR=%b Stall=%b", $time,
                         A_out, Rd_out, RegW_out, MemW_out, MemR_out, Stall_out);
            end
        end
    endtask

    initial begin
        #12 reset = 0;
        A_in = 32'hDEADBEEF; Rd_in = 3; RegW_in = 1; MemW_in = 1; MemR_in = 1;
        @(posedge clk); #1 check(32'hDEADBEEF, 3, 1, 1, 1, 0);

        Stall = 1; A_in = 32'hAAAAAAAA; Rd_in = 4;         // bubble: data loads, controls cleared
        @(posedge clk); #1 check(32'hAAAAAAAA, 4, 0, 0, 0, 1);

        Stall = 0; A_in = 32'h12345678; Rd_in = 5;
        @(posedge clk); #1 check(32'h12345678, 5, 1, 1, 1, 0);

        if (errors == 0) $display("tb_ID_EX: PASS");
        else             $display("tb_ID_EX: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
