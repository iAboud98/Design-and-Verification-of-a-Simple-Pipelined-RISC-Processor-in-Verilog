// PC_Control: selects the next PC (Logisim "PC control" ROM, decoded).
//   PC      = current fetch PC (already = address of decode instruction + 1)
//   Branch / J / CLL target = PC + Ext_Imm - 1  (= instruction address + Imm)
//   JR target               = BusA (register file output, not forwarded)
//   LDW/SDW first cycle     = hold PC
//   every other opcode (incl. the NOP 0xFC000000 inserted by Kill) = PC + 1
module PC_Control (
    input  [31:0] PC,
    input  [31:0] BusA,
    input  [31:0] Ext_Imm,
    input  [5:0]  OP,
    input         Zero,
    input         Less,
    input         Greater,
    input         Delay,
    input         LDWSDW,

    output reg [31:0] NextPC,
    output     [31:0] ReturnAddress
);

    wire [31:0] PC_plus_1   = PC + 32'd1;
    wire [31:0] Target      = PC + (Ext_Imm - 32'd1);

    assign ReturnAddress = PC;

    always @(*) begin
        case (OP)
            6'd8, 6'd9: NextPC = (Delay && LDWSDW) ? PC : PC_plus_1;   // LDW / SDW
            6'd10:      NextPC = Zero    ? Target : PC_plus_1;          // BZ
            6'd11:      NextPC = Greater ? Target : PC_plus_1;          // BGZ
            6'd12:      NextPC = Less    ? Target : PC_plus_1;          // BLZ
            6'd13:      NextPC = BusA;                                  // JR
            6'd14, 6'd15: NextPC = Target;                              // J / CLL
            default:    NextPC = PC_plus_1;
        endcase
    end

endmodule
