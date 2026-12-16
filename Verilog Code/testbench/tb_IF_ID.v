// tb_IF_ID: self-checking test of the IF/ID register (holds on Delay, async reset).
`timescale 1ns/1ps
`include "src/IF_ID.v"

module tb_IF_ID;
    reg  clk = 0, reset = 1, Delay = 0;
    reg  [31:0] inst_in = 0, npc_in = 0;
    wire [31:0] inst_out, npc_out;
    integer errors = 0;

    IF_ID uut (.clk(clk), .reset(reset), .Delay(Delay),
               .instruction_in(inst_in), .NextPC_in(npc_in),
               .instruction_out(inst_out), .NextPC_out(npc_out));

    always #5 clk = ~clk;

    task check(input [31:0] ei, input [31:0] ep);
        begin
            if (inst_out !== ei || npc_out !== ep) begin
                errors = errors + 1;
                $display("FAIL at %0t: inst=%h npc=%h (expected %h %h)", $time, inst_out, npc_out, ei, ep);
            end
        end
    endtask

    initial begin
        #7 check(0, 0);                               // reset
        #5 reset = 0;
        inst_in = 32'h11111111; npc_in = 1; @(posedge clk); #1 check(32'h11111111, 1);
        Delay = 1; inst_in = 32'h22222222; npc_in = 2; @(posedge clk); #1 check(32'h11111111, 1);
        Delay = 0; @(posedge clk); #1 check(32'h22222222, 2);
        reset = 1; #1 check(0, 0);
        if (errors == 0) $display("tb_IF_ID: PASS");
        else             $display("tb_IF_ID: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
