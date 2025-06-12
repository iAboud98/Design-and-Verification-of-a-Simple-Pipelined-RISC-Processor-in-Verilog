module PC_Control (
    input  reset,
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
  	
    assign ReturnAddress = PC;
    always @(*) begin

        if (reset) begin
            NextPC = 32'd1;
        end else begin

            case (OP)
                6'd0, 6'd1, 6'd2, 6'd3, 6'd4, 6'd5, 6'd6, 6'd7: begin
                    NextPC = PC + 1;
                end
                6'd8, 6'd9: begin
                    if (Delay && LDWSDW)
                        NextPC = PC;
                    else
                        NextPC = PC + 1;
                end
                6'd10: begin
                    if (Zero)
                        NextPC = PC + Ext_Imm - 1;
                    else
                        NextPC = PC + 1;
                end
                6'd11: begin
                    if (Greater)
                        NextPC = PC + Ext_Imm - 1;
                    else
                        NextPC = PC + 1;
                end
                6'd12: begin
                    if (Less)
                        NextPC = PC + Ext_Imm - 1;
                    else
                        NextPC = PC + 1;
                end
                6'd13: begin
                    NextPC = BusA;
                end
                6'd14,
                6'd15: begin
                    NextPC = PC + Ext_Imm -1;
                end
                default: begin
                    NextPC = PC;
                end
            endcase
        end
    end

endmodule
