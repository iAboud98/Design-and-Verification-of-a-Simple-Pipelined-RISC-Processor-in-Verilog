// module Control_Unit (														
//     input clk,
//     input reset,
//     input [5:0] OP,
//     input Error,
// 	input stall,

//     output    RegWrite,
//     output    MemRead,
//     output    MemWrite,
//     output    [1:0] ALUSrc,
//     output    RegSrc,
//     output    [1:0] WBdata,
//     output    [1:0] ALUop,
//     output    ExtOp,

// 	output       delay,
//     output       validMemInst,
//     output       secondCycle,

//     output [1:0] RA_needed,
//     output [1:0] RB_needed
// );
//     wire clear, count;
//     reg [1:0] counterData;
//     reg [10:0] ROM [63:0];

//     wire isLDW = (OP == 6'd8);
//     wire isSDW = (OP == 6'd9);
//     assign validMemInst = isLDW | isSDW;

//     wire LDWSDW = validMemInst & ~Error;

//     assign secondCycle = (counterData == 2'd2);
//     assign clear = ~validMemInst;
//     assign count = LDWSDW & ~stall;	
//     assign delay = LDWSDW & ~secondCycle;	 

//     always @(posedge clk or posedge reset) begin
//         if (reset || clear)
//             counterData <= 2'd0;
//         else if (count) begin
//             if (counterData == 2'd0)
//                 counterData <= 2'd1;
//             else if (counterData == 2'd1)
//                 counterData <= 2'd2;
//             else
//                 counterData <= 2'd1; 
//         end
//     end


//     // always @(*) begin
//     //     if (reset == 1'b1) delay = 1'b0;
//     //     else if (count == 1'b1) delay = LDWSDW & ~ secondCycle;
//     // end
    


//     integer i;

//     initial begin
//         $readmemh("data/control_rom.dat", ROM, 0, 15);
//         for (i = 16; i < 64; i = i + 1) begin
//             ROM[i] = 11'b0;
//         end
//     end

//     wire [10:0] control_word;

//     assign control_word = (!Error && OP < 64 && ROM[OP] !== 11'bx) ? ROM[OP] : 11'b0;

//     assign {ExtOp, ALUop, WBdata, RegSrc, ALUSrc, MemWrite, MemRead, RegWrite} = control_word;


//     assign RB_needed = ~(
//         (OP > 6'd9) |
//         (OP == 6'd4) |
//         (OP == 6'd5)
//     ) ? 2'b11 : 2'b00;

//     assign RA_needed = ~(
//         (OP == 6'd14) |
//         (OP == 6'd15)
//     ) ? 2'b11 : 2'b00;

//     // always @(*) begin
//     //     if ($time == 5) begin 
//     //         $display("Control Unit Initialized");
//     //         $display("OP: %02h, Error: %b, LDWSDW: %b, secondCycle: %b, delay: %b", OP, Error, LDWSDW, secondCycle, delay);
//     //         $display("RegWrite: %b, MemRead: %b, MemWrite: %b", RegWrite, MemRead, MemWrite);
//     //         $display("ALUSrc: %b, RegSrc: %b, WBdata: %b, ALUop: %b", ALUSrc, RegSrc, WBdata, ALUop);
//     //         $display("RA_needed: %b, RB_needed: %b", RA_needed, RB_needed);
//     //     end
//     // end


// endmodule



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

	output       delay,
    output       validMemInst,
    output       secondCycle,

    output [1:0] RA_needed,
    output [1:0] RB_needed
);
    wire clear, count;
    reg [1:0] counterData;

    wire isLDW = (OP == 6'd8);
    wire isSDW = (OP == 6'd9);
    assign validMemInst = isLDW | isSDW;

    wire LDWSDW = validMemInst & ~Error;

    assign secondCycle = (counterData == 2'd2);
    assign clear = ~validMemInst;
    assign count = LDWSDW & ~stall;		 
	assign delay = LDWSDW & ~ secondCycle;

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

	always @(*) begin
	    // Default values
	    RegWrite = 0;
	    MemRead  = 0;
	    MemWrite = 0;
	    ALUSrc   = 2'b00;
	    RegSrc   = 0;
	    WBdata   = 2'b00;
	    ALUop    = 2'b00;
	    ExtOp    = 0;
		    case (OP)
		        6'b000000: begin // OR
		            RegWrite = 1;
		            WBdata   = 2'b01;
		        end
		
		        6'b000001: begin // ADD
		            RegWrite = 1;
		            ALUop    = 2'b01;
		            WBdata   = 2'b01;
		        end
		
		        6'b000010: begin // SUB
		            RegWrite = 1;
		            ALUop    = 2'b10;
		            WBdata   = 2'b01;
		        end
		
		        6'b000011: begin // CMP
		            RegWrite = 1;
		            ALUop    = 2'b11;
		            WBdata   = 2'b01;
		        end
		
		        6'b000100: begin // ORI
		            RegWrite = 1;
		            WBdata   = 2'b01;
		            ALUSrc   = 2'b01;
		        end
		
		        6'b000101: begin // ADDI
		            RegWrite = 1;
		            ALUop    = 2'b01;
		            WBdata   = 2'b01;
		            ALUSrc   = 2'b01;
		            ExtOp    = 1;
		        end
		
		        6'b000110: begin // LW
		            RegWrite = 1;
		            MemRead  = 1;
		            ALUop    = 2'b01;
		            ALUSrc   = 2'b01;
		            ExtOp    = 1;
		        end
		
		        6'b000111: begin // SW
		            MemWrite = 1;
					RegSrc   = 1;
		            ALUop    = 2'b01;
		            ALUSrc   = 2'b01;
		            ExtOp    = 1;
		        end
		
		        6'b001000: begin // LDW
		            RegWrite = 1;
		            MemRead  = 1;
		            ALUop    = 2'b01;
		            ALUSrc   = 2'b01;
		            ExtOp    = 1;
		        end
		
		        6'b001001: begin // SDW
		            MemWrite = 1;
					RegSrc   = 1;
		            ALUop    = 2'b01;
		            ALUSrc   = 2'b01;
		            ExtOp    = 1;
		        end
		
		        6'b001010: begin // BZ
		            ALUop    = 2'b11;
		            ALUSrc   = 2'b10;
					ExtOp    = 1;
		        end
		
		        6'b001011: begin // BGZ
		            ALUop    = 2'b11;
		            ALUSrc   = 2'b10;
					ExtOp    = 1;
		        end
		
		        6'b001100: begin // BLZ
		            ALUop    = 2'b11;
		            ALUSrc   = 2'b10;
					ExtOp    = 1;
		        end
		
		        6'b001101: begin // JR
		            ALUSrc   = 2'b10;
					WBdata   = 2'b10;
					ExtOp    = 1;
		        end
		
		        6'b001110: begin // J
		            ALUSrc   = 2'b10;
					WBdata   = 2'b10;
					ExtOp    = 1;
		        end
		
		        6'b001111: begin // CLL
		            RegWrite = 1;
					ALUSrc   = 2'b10;
		            WBdata   = 2'b10;
					ExtOp    = 1;
		        end
		
		        default: begin
		            // all defaults already handled
		        end
		    endcase
	end

	/*always @(*) begin
    $display("CONTROL UNIT | OP=%02d | RegWrite=%b | MemRead=%b | MemWrite=%b | ALUSrc=%b | RegSrc=%b | WBdata=%b | ALUop=%b | ExtOp=%b | Delay=%b | SecondCycle=%b | RA_needed=%b | RB_needed=%b",
        OP, RegWrite, MemRead, MemWrite, ALUSrc, RegSrc, WBdata, ALUop, ExtOp, delay, secondCycle, RA_needed, RB_needed);
	end*/
    assign RB_needed = ~(
        (OP > 6'd9) |
        (OP == 6'd4) |
        (OP == 6'd5)
    ) ? 2'b11 : 2'b00;

    assign RA_needed = ~(
        (OP == 6'd14) |
        (OP == 6'd15)
    ) ? 2'b11 : 2'b00;

endmodule						   
