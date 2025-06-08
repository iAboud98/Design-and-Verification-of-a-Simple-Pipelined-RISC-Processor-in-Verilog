`timescale 1ns/1ps
`include "../src/Stall_Detection.v"  // Adjust the path as needed

module tb_Stall;

  // Inputs
  reg MEMRead_EX;
  reg SecondCycle;
  reg [3:0] Ra_Needed, Rb_Needed;
  reg [3:0] Rd_EX, Ra, Rb;

  // Output
  wire stall;

  // Instantiate DUT (Device Under Test)
  Stall_Detection uut (
    .MEMRead_EX(MEMRead_EX),
    .SecondCycle(SecondCycle),
    .Ra_Needed(Ra_Needed),
    .Rb_Needed(Rb_Needed),
    .Rd_EX(Rd_EX),
    .Ra(Ra),
    .Rb(Rb),
    .stall(stall)
  );

  initial begin
    $display("Time\tMEMRead_EX\tSecondCycle\tRa\tRb\tRd_EX\tRa_Needed[0]\tRb_Needed[0]\tStall");
    $display("--------------------------------------------------------------------------------------");

    // Test 1: No hazard, MEMRead_EX = 0
    MEMRead_EX = 0; SecondCycle = 0;
    Rd_EX = 4'd3; Ra = 4'd3; Rb = 4'd5;
    Ra_Needed = 4'b0001; Rb_Needed = 4'b0001;
    #5 $display("%0dns\t%b\t\t%b\t\t%0d\t%0d\t%0d\t%b\t\t%b\t\t%b", $time, MEMRead_EX, SecondCycle, Ra, Rb, Rd_EX, Ra_Needed[0], Rb_Needed[0], stall);

    // Test 2: MEMRead hazard with Ra
    MEMRead_EX = 1; SecondCycle = 0;
    Rd_EX = 4'd3; Ra = 4'd3; Rb = 4'd5;
    Ra_Needed = 4'b0001; Rb_Needed = 4'b0000;
    #5 $display("%0dns\t%b\t\t%b\t\t%0d\t%0d\t%0d\t%b\t\t%b\t\t%b", $time, MEMRead_EX, SecondCycle, Ra, Rb, Rd_EX, Ra_Needed[0], Rb_Needed[0], stall);

    // Test 3: MEMRead hazard with Rb
    MEMRead_EX = 1; SecondCycle = 0;
    Rd_EX = 4'd5; Ra = 4'd2; Rb = 4'd5;
    Ra_Needed = 4'b0000; Rb_Needed = 4'b0001;
    #5 $display("%0dns\t%b\t\t%b\t\t%0d\t%0d\t%0d\t%b\t\t%b\t\t%b", $time, MEMRead_EX, SecondCycle, Ra, Rb, Rd_EX, Ra_Needed[0], Rb_Needed[0], stall);

    // Test 4: MEMRead hazard but SecondCycle is 1 => no stall
    MEMRead_EX = 1; SecondCycle = 1;
    Rd_EX = 4'd5; Ra = 4'd2; Rb = 4'd5;
    Ra_Needed = 4'b0000; Rb_Needed = 4'b0001;
    #5 $display("%0dns\t%b\t\t%b\t\t%0d\t%0d\t%0d\t%b\t\t%b\t\t%b", $time, MEMRead_EX, SecondCycle, Ra, Rb, Rd_EX, Ra_Needed[0], Rb_Needed[0], stall);

    // Test 5: No dependencies match => no stall
    MEMRead_EX = 1; SecondCycle = 0;
    Rd_EX = 4'd7; Ra = 4'd2; Rb = 4'd3;
    Ra_Needed = 4'b0001; Rb_Needed = 4'b0001;
    #5 $display("%0dns\t%b\t\t%b\t\t%0d\t%0d\t%0d\t%b\t\t%b\t\t%b", $time, MEMRead_EX, SecondCycle, Ra, Rb, Rd_EX, Ra_Needed[0], Rb_Needed[0], stall);

    $finish;
  end

endmodule
