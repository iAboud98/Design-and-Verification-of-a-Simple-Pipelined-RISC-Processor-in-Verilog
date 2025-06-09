`include "../src/Instructions_Cache.v"
`timescale 1ns / 1ps

module tb_Instructions_Cache();	  
	
    reg [15:0] address;
	wire [31:0] inst;
	
	Instructions_Cache MEM(address, inst);
	
	initial begin
		address = 0;
		$monitor("time = %0d,\tAddress = %h => Instruction = %h",$time, address, inst);
		repeat(23) begin
			#(10);
			address = address + 1;
		end	
	end

endmodule
