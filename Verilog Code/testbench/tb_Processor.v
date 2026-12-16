// tb_Processor: system testbench for Pipelined_RISC_Processor.
//
// Run from the "Verilog Code" directory:
//   iverilog -g2012 -o sim.out testbench/tb_Processor.v && vvp sim.out
//
// Plusargs (all optional):
//   +prog=<file>    instruction memory image (default data/Instructions.dat)
//   +data=<file>    data memory image        (default data/DataFile.dat)
//   +cycles=<n>     clock cycles to run after reset (default 60)
//   +trace=<file>   machine-readable per-cycle trace (used by cosim/run_cosim.sh)
//   +quiet          do not print the per-cycle table
//
// Outputs: Processor.vcd waveform, a per-cycle table on stdout, and a final
// dump of the registers and the first data-memory words.

`timescale 1ns/1ps
`include "Pipelined_RISC_Processor.v"

module tb_Processor;

    reg clk   = 1'b0;
    reg reset = 1'b1;

    Pipelined_RISC_Processor dut (.clk(clk), .reset(reset));

    always #5 clk = ~clk;

    integer cycles, cycle, trace_fd, i;
    reg [8*256-1:0] trace_file;
    reg quiet;

    // shortcuts into the design
    wire [31:0] PC     = dut.PC_Fetch;
    wire [31:0] IR     = dut.Instruction_IFID;
    wire [31:0] R [0:14];
    genvar g;
    generate
        for (g = 0; g < 15; g = g + 1) begin : regs
            assign R[g] = dut.decode_stage.register_file.registers[g];
        end
    endgenerate

    // Trace values with any x/z bit are written as "X" (Logisim: floating/error).
    task write_trace_line;
        begin
            $fwrite(trace_fd, "%0d PC=", cycle);
            if (^PC === 1'bx) $fwrite(trace_fd, "X"); else $fwrite(trace_fd, "%08h", PC);
            $fwrite(trace_fd, " IR=");
            if (^IR === 1'bx) $fwrite(trace_fd, "X"); else $fwrite(trace_fd, "%08h", IR);
            $fwrite(trace_fd, " S=%b K=%b D=%b C2=%b", dut.Stall, dut.Kill, dut.Delay, dut.SecondCycle);
            for (i = 0; i < 15; i = i + 1) begin
                if (^R[i] === 1'bx) $fwrite(trace_fd, " R%0d=X", i);
                else                $fwrite(trace_fd, " R%0d=%08h", i, R[i]);
            end
            if (dut.MemWrite_MEM)
                $fwrite(trace_fd, " MW[%08h]=%08h", dut.ALU_result_MEM, dut.BusB_MEM);
            $fwrite(trace_fd, "\n");
        end
    endtask

    task print_cycle;
        begin
            $display("%4d | PC=%3d IR=%h | S=%b K=%b D=%b 2nd=%b | R0-R7: %h %h %h %h %h %h %h %h",
                     cycle, PC, IR, dut.Stall, dut.Kill, dut.Delay, dut.SecondCycle,
                     R[0], R[1], R[2], R[3], R[4], R[5], R[6], R[7]);
            $display("     |                              R8-R14: %h %h %h %h %h %h %h%s",
                     R[8], R[9], R[10], R[11], R[12], R[13], R[14],
                     dut.MemWrite_MEM ? "  <- mem write" : "");
        end
    endtask

    initial begin
        if (!$value$plusargs("cycles=%d", cycles)) cycles = 60;
        quiet = $test$plusargs("quiet");
        trace_fd = 0;
        if ($value$plusargs("trace=%s", trace_file))
            trace_fd = $fopen(trace_file, "w");

        $dumpfile("Processor.vcd");
        $dumpvars(0, tb_Processor);

        // hold reset over two rising edges, release while the clock is low
        #22 reset = 1'b0;

        for (cycle = 0; cycle <= cycles; cycle = cycle + 1) begin
            #2;                        // sample just before the next rising edge
            if (trace_fd) write_trace_line;
            if (!quiet)   print_cycle;
            if (cycle < cycles) @(posedge clk) #7;
        end

        $display("\n==== Final register file ====");
        for (i = 0; i < 15; i = i + 1)
            $display("R%-2d = %h  (%0d)", i, R[i], $signed(R[i]));

        $display("\n==== Data memory [0..31] ====");
        for (i = 0; i < 32; i = i + 1)
            $display("Mem[%2d] = %h", i, dut.memory_stage.memory.RAM[i]);

        if (trace_fd) $fclose(trace_fd);
        $finish;
    end

endmodule
