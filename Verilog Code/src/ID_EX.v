module ID_EX(
    input  clk,
    input  reset,
    input  Stall,
    input  [31:0] ReturnAddress_in,
    input  [3:0] Rd_in,
    input  [1:0] WB_data_in,
    input  RegWrite_in,
    input  MemWrite_in,
    input  MemRead_in,
    input  [31:0] BusB_in,
    input  [1:0] ALUop_in,
    input  [31:0] ALU_A_in,
    input  [31:0] ALU_B_in,

    output reg [31:0] ALU_B_out,
    output reg [31:0] ALU_A_out,
    output reg [1:0] ALUop_out,
    output reg [31:0] BusB_out,
    output reg MemRead_out,
    output reg MemWrite_out,
    output reg RegWrite_out,
    output reg [1:0] WB_data_out,
    output reg [3:0] Rd_out,
    output reg [31:0] ReturnAddress_out,
    output reg Stall_out
);  

    always @(posedge clk) begin
        if (reset) begin
            ALU_B_out <= 32'b0;
            ALU_A_out <= 32'b0;
            ALUop_out <= 2'b0;
            BusB_out <= 32'b0;
            MemRead_out <= 1'b0;
            MemWrite_out <= 1'b0;
            RegWrite_out <= 1'b0;
            WB_data_out <= 2'b0;
            Rd_out <= 4'b0;
            ReturnAddress_out <= 32'b0;
            Stall_out <= 1'b0;
        end else if (Stall) begin
            ALU_B_out <= ALU_B_out;
            ALU_A_out <= ALU_A_out;
            ALUop_out <= ALUop_out;
            BusB_out <= BusB_out;
            MemRead_out <= MemRead_out;
            MemWrite_out <= MemWrite_out;
            RegWrite_out <= RegWrite_out;
            WB_data_out <= WB_data_out;
            Rd_out <= Rd_out;
            ReturnAddress_out <= ReturnAddress_out;
            Stall_out <= Stall_out;
        end else begin
            ALU_B_out <= ALU_B_in;
            ALU_A_out <= ALU_A_in;
            ALUop_out <= ALUop_in;
            BusB_out <= BusB_in;
            MemRead_out <= MemRead_in;
            MemWrite_out <= MemWrite_in;
            RegWrite_out <= RegWrite_in;
            WB_data_out <= WB_data_in;
            Rd_out <= Rd_in;
            ReturnAddress_out <= ReturnAddress_in; 
            Stall_out <= Stall; 
        end
    end

    // initial begin
    //     $strobe("\nTime: %4t", $time);
    //     $strobe("          | ALU_A_out: %08h | ALU_B_out: %08h", ALU_A_out, ALU_B_out);
    //     $strobe("          | ALUop_out: %02b | BusB_out: %08h", ALUop_out, BusB_out);
    //     $strobe("          | MemRead: %b | MemWrite: %b | RegWrite: %b", MemRead_out, MemWrite_out, RegWrite_out);
    //     $strobe("          | WB_data: %02b | Rd: %01h | ReturnAddr: %08h | Stall_out: %b",
    //             WB_data_out, Rd_out, ReturnAddress_out, Stall_out);
    // end

    // always @(posedge clk) begin
    //     $strobe("\nTime: %4t", $time);
    //     $strobe("          | ALU_A_out: %08h | ALU_B_out: %08h", ALU_A_out, ALU_B_out);
    //     $strobe("          | ALUop_out: %02b | BusB_out: %08h", ALUop_out, BusB_out);
    //     $strobe("          | MemRead: %b | MemWrite: %b | RegWrite: %b", MemRead_out, MemWrite_out, RegWrite_out);
    //     $strobe("          | WB_data: %02b | Rd: %01h | ReturnAddr: %08h | Stall_out: %b",
    //             WB_data_out, Rd_out, ReturnAddress_out, Stall_out);
    // end



endmodule
