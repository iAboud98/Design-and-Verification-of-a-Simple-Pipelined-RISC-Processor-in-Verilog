module Stall_Detection(
    input  MEMRead_EX,
    input  SecondCycle,
    input  [1:0] Ra_Needed, Rb_Needed,
    input  [3:0] Rd_EX, Ra, Rb,
    output stall
);

    assign stall = MEMRead_EX && ~SecondCycle && (
                    (Rd_EX == Ra && Ra_Needed[0]) ||
                    (Rd_EX == Rb && Rb_Needed[0])
                  );


endmodule
