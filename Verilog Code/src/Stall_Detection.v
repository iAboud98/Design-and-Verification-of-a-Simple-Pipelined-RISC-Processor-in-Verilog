// Stall_Detection: load-use hazard. Stall when the instruction in EX is a load
// whose Rd is a source register needed by the decode instruction. Never stalls
// in the second cycle of an LDW/SDW.
module Stall_Detection (
    input        MEMRead_EX,
    input        SecondCycle,
    input  [1:0] Ra_Needed,
    input  [1:0] Rb_Needed,
    input  [3:0] Rd_EX,
    input  [3:0] Ra,
    input  [3:0] Rb,
    output       stall
);

    assign stall = MEMRead_EX & ~SecondCycle &
                   (((Rd_EX == Ra) & Ra_Needed[0]) | ((Rd_EX == Rb) & Rb_Needed[0]));

endmodule
