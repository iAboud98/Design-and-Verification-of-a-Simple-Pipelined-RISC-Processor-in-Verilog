// Control_Unit: main decoder + LDW/SDW two-cycle sequencer (Logisim "Control Unit").
//
// Control word (same contents as the Logisim ROM / data/control_rom.dat):
//   {ExtOp, ALUop[1:0], WBdata[1:0], RegSrc, ALUSrc[1:0], MemWrite, MemRead, RegWrite}
// The whole word is forced to 0 for an LDW/SDW with an odd Rd (Error), which
// turns that instruction into a NOP.
//
// Sequencer: a 2-bit counter clocked on the FALLING clock edge, cleared
// asynchronously whenever the decode instruction is not a valid LDW/SDW.
//   0 -> 1 during the first decode cycle, 1 -> 2 during the second
//   (the 1 -> 2 step is blocked by a stall), 2 wraps to 1 for back-to-back LDW/SDW.
//   secondCycle = (counter == 2); Delay = LDWSDW & ~secondCycle.
module Control_Unit (
    input        clk,
    input        reset,
    input  [5:0] OP,
    input        Error,
    input        stall,

    output       RegWrite,
    output       MemRead,
    output       MemWrite,
    output [1:0] ALUSrc,
    output       RegSrc,
    output [1:0] WBdata,
    output [1:0] ALUop,
    output       ExtOp,

    output       delay,
    output       LDWSDW,
    output       secondCycle,

    output [1:0] RA_needed,
    output [1:0] RB_needed
);

    // ---------------- main decoder (ROM) ----------------
    reg [10:0] rom_word;
    always @(*) begin
        case (OP)
            6'd0:  rom_word = 11'h041;  // OR
            6'd1:  rom_word = 11'h141;  // ADD
            6'd2:  rom_word = 11'h241;  // SUB
            6'd3:  rom_word = 11'h341;  // CMP
            6'd4:  rom_word = 11'h049;  // ORI
            6'd5:  rom_word = 11'h549;  // ADDI
            6'd6:  rom_word = 11'h50b;  // LW
            6'd7:  rom_word = 11'h52c;  // SW
            6'd8:  rom_word = 11'h50b;  // LDW
            6'd9:  rom_word = 11'h52c;  // SDW
            6'd10: rom_word = 11'h710;  // BZ
            6'd11: rom_word = 11'h710;  // BGZ
            6'd12: rom_word = 11'h710;  // BLZ
            6'd13: rom_word = 11'h490;  // JR
            6'd14: rom_word = 11'h490;  // J
            6'd15: rom_word = 11'h491;  // CLL
            default: rom_word = 11'h000;
        endcase
    end

    wire isLDWSDW   = (OP == 6'd8) | (OP == 6'd9);
    wire error_nop  = Error & isLDWSDW;           // odd Rd on LDW/SDW

    assign {ExtOp, ALUop, WBdata, RegSrc, ALUSrc, MemWrite, MemRead, RegWrite} =
           error_nop ? 11'h000 : rom_word;

    // ---------------- LDW / SDW sequencer ----------------
    assign LDWSDW = isLDWSDW & ~Error;

    reg  [1:0] counter;
    wire clear    = reset | ~LDWSDW;
    wire count_en = LDWSDW & ((counter != 2'd1) | ~stall);

    always @(negedge clk or posedge clear) begin
        if (clear)
            counter <= 2'd0;
        else if (count_en)
            counter <= (counter == 2'd2) ? 2'd1 : counter + 2'd1;
    end

    assign secondCycle = (counter == 2'd2);
    assign delay       = LDWSDW & ~secondCycle;

    // ---------------- operand usage (for stall/forwarding) ----------------
    // Logisim uses a signed 6-bit comparator for "OP > 9".
    assign RB_needed = ~(($signed(OP) > $signed(6'd9)) | (OP == 6'd4) | (OP == 6'd5)) ? 2'b11 : 2'b00;
    assign RA_needed = ~((OP == 6'd14) | (OP == 6'd15)) ? 2'b11 : 2'b00;

endmodule
