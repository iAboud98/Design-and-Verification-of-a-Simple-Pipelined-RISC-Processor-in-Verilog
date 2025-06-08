module Memory(
    input clk, MemW, MemR,
    input [15:0] address,
    input [31:0] Data_in,
    output reg [31:0] Data_out
);
  
    reg [31:0] RAM[0:65535];
    integer i;
    
    initial begin
        // Load values from DataFile.dat into the first 16 memory slots
        $readmemh("../src/DataFile.dat", RAM, 0, 15);

        // Initialize the rest of the memory slots to zero
        for (i = 16; i < 65536; i = i + 1) begin
            RAM[i] = 32'h00000000;
        end
    end
    
    always @(*) begin
        if (MemR) 
            Data_out = RAM[address];	
        else 
            Data_out = 32'hxxxxxxxx;
    end
    
    always @(posedge clk) begin 
        if (MemW) begin
            RAM[address] <= Data_in; 
        end
    end
endmodule