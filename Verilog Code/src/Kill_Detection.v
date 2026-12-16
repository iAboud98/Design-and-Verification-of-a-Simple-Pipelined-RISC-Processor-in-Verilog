// Kill_Detection: a taken branch or any jump in decode replaces the fetched
// instruction with a NOP.
module Kill_Detection (
    input  [5:0] OPCode,
    input        Zero,
    input        GT,
    input        LT,
    output       kill
);

    assign kill = (OPCode == 6'd10 & Zero) |   // BZ
                  (OPCode == 6'd11 & GT)   |   // BGZ
                  (OPCode == 6'd12 & LT)   |   // BLZ
                  (OPCode == 6'd13)        |   // JR
                  (OPCode == 6'd14)        |   // J
                  (OPCode == 6'd15);           // CLL

endmodule
