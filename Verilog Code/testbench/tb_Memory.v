`timescale 1ns / 1ps
`include "../src/Memory.v"

module tb_Memory;

    reg clk, MemW, MemR;
    reg [15:0] address;
    reg [31:0] Data_in;
    wire [31:0] Data_out;

    // Instantiate the Memory module
    Memory uut (
        .clk(clk),
        .MemW(MemW),
        .MemR(MemR),
        .address(address),
        .Data_in(Data_in),
        .Data_out(Data_out)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        // Initialize signals
        clk = 0;
        MemW = 0;
        MemR = 0;
        address = 16'h0000;
        Data_in = 32'h00000000;

        // Test reading from DataFile.dat initialized memory
        #10; MemR = 1; address = 16'h0000; #10; MemR = 0;
        $display("Address 0x0000: Data_out = %h (Expected: value from DataFile.dat)", Data_out);

        #10; MemR = 1; address = 16'h0005; #10; MemR = 0;
        $display("Address 0x0005: Data_out = %h (Expected: value from DataFile.dat)", Data_out);

        // Test reading from zero-initialized memory
        #10; MemR = 1; address = 16'h0010; #10; MemR = 0;
        $display("Address 0x0010: Data_out = %h (Expected: 00000000)", Data_out);

        // Test writing and reading
        #10; MemW = 1; address = 16'h0011; Data_in = 32'hCAFEBABE; #10; MemW = 0;
        #10; MemR = 1; address = 16'h0011; #10; MemR = 0;
        $display("Address 0x0011: Data_out = %h (Expected: cafebabe)", Data_out);

        // Test reading from address greater than 16 (should be zero)
        #10; MemR = 1; address = 16'h0020; #10; MemR = 0;
        $display("Address 0x0020: Data_out = %h (Expected: 00000000)", Data_out);

        #10; $finish;
    end

endmodule