module Control_Unit (														
    input clk,
    input reset,
    input [5:0] OP,
    input Error,
	input stall,

    output reg   RegWrite,
    output reg   MemRead,
    output reg   MemWrite,
    output reg [1:0] ALUSrc,
    output reg   RegSrc,
    output reg [1:0] WBdata,
    output reg [1:0] ALUop,
    output reg   ExtOp,

    output       clear,			  
	output       delay,
    output       count,
    output reg [1:0] counterData,
    output       LDWSDW,
    output       secondCycle,

    output [1:0] RA_needed,
    output [1:0] RB_needed
);

    reg [10:0] ROM [63:0];

    wire isLDW = (OP == 6'd8);
    wire isSDW = (OP == 6'd9);
    assign LDWSDW = isLDW | isSDW;

    wire validMemInst = LDWSDW & ~Error;

    assign secondCycle = (counterData == 2'd2);
    assign clear = ~LDWSDW;
    assign count = validMemInst & ~stall;		 
	assign delay = validMemInst & ~ secondCycle;

    always @(posedge clk or posedge reset) begin
        if (reset || clear)
            counterData <= 2'd0;
        else if (count) begin
            if (counterData == 2'd0)
                counterData <= 2'd1;
            else if (counterData == 2'd1)
                counterData <= 2'd2;
            else
                counterData <= 2'd1; 
        end
    end

    integer i;

    initial begin
        $readmemh("../src/control_rom.dat", ROM, 0, 15);
        for (i = 16; i < 64; i = i + 1) begin
            ROM[i] = 11'b0;
        end
    end

    always @(*) begin
        {RegWrite, MemRead, MemWrite, ALUSrc, RegSrc, WBdata, ALUop, ExtOp} = 0;

        if (!Error && OP < 64) begin
            if (ROM[OP] !== 11'bx)
                {ExtOp, ALUop, WBdata, RegSrc, ALUSrc, MemWrite, MemRead, RegWrite} = ROM[OP];
        end
    end

    assign RB_needed = ~(
        (OP > 6'd9) |
        (OP == 6'd4) |
        (OP == 6'd5) |
        (OP == 6'd7) |
        (OP == 6'd8)
    ) ? 2'b11 : 2'b00;

    assign RA_needed = ~(
        (OP == 6'd14) |
        (OP == 6'd15)
    ) ? 2'b11 : 2'b00;

endmodule										
