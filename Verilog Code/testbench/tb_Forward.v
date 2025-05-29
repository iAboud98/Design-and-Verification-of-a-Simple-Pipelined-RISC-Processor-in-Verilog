`timescale 1ns / 1ps
`include "../src/Forward.v"

module tb_Forward;

    reg [3:0] Ra, Rd_EX, Rd_MEM, Rd_WB;
    reg EX_WE, MEMRead_EX, MEM_WE, WB_WE;
    wire [1:0] Forward;

    Forward uut (
        .Ra(Ra),
        .Rd_EX(Rd_EX),
        .Rd_MEM(Rd_MEM),
        .Rd_WB(Rd_WB),
        .EX_WE(EX_WE),
        .MEMRead_EX(MEMRead_EX),
        .MEM_WE(MEM_WE),
        .WB_WE(WB_WE),
        .Forward(Forward)
    );

    initial begin
        $display("Time | Ra Rd_EX Rd_MEM Rd_WB | EX_WE MEMRead_EX MEM_WE WB_WE | Forward");
        $monitor("%4t | %2h    %2h    %2h    %2h  |  %b     %b         %b     %b   | %b", 
                 $time, Ra, Rd_EX, Rd_MEM, Rd_WB, EX_WE, MEMRead_EX, MEM_WE, WB_WE, Forward);

        Ra = 4'hA; Rd_EX = 4'hA; Rd_MEM = 4'hA; Rd_WB = 4'hA; EX_WE = 1; MEMRead_EX = 0; MEM_WE = 1; WB_WE = 1;
        #10;

        Ra = 4'hB; Rd_EX = 4'h0; Rd_MEM = 4'h0; Rd_WB = 4'hB; EX_WE = 0; MEMRead_EX = 0; MEM_WE = 0; WB_WE = 1;
        #10;

        Ra = 4'h1; Rd_EX = 4'h2; Rd_MEM = 4'h3; Rd_WB = 4'h4; EX_WE = 1; MEMRead_EX = 1; MEM_WE = 1; WB_WE = 1;
        #10;

        Ra = 4'h5; Rd_EX = 4'h5; Rd_MEM = 4'h6; Rd_WB = 4'h7; EX_WE = 1; MEMRead_EX = 1; MEM_WE = 0; WB_WE = 0;
        #10;

        Ra = 4'h9; Rd_EX = 4'h8; Rd_MEM = 4'h9; Rd_WB = 4'h9; EX_WE = 0; MEMRead_EX = 0; MEM_WE = 1; WB_WE = 0;
        #10;

        Ra = 4'hF; Rd_EX = 4'hF; Rd_MEM = 4'hE; Rd_WB = 4'hD; EX_WE = 1; MEMRead_EX = 0; MEM_WE = 1; WB_WE = 1;
        #10;

        $finish;
    end

endmodule
