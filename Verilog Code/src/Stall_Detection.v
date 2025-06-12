module Stall_Detection(
    input  MEMRead_EX,
    input  SecondCycle,
    input  [1:0] Ra_Needed, Rb_Needed,
    input  [3:0] Rd_EX, Ra, Rb,
    output reg stall
);

    always @(*) begin
        stall = 1'b0; 

        if (
        MEMRead_EX && ~SecondCycle &&
        (
            (Rd_EX == Ra && Ra_Needed[0]) ||
            (Rd_EX == Rb && Rb_Needed[0])
        )
        )
        stall = 1'b1;
        else
        stall = 1'b0;
    end

endmodule