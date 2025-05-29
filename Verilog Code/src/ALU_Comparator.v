`include "../src/comparator.v"

module ALU_Comparator (
    input wire [31:0] ALU_A,
    input wire [31:0] ALU_B,
    output wire eq,
    output wire gt,
    output wire lt
);
    
    comparator #(32) comp (.a(ALU_A), .b(ALU_B), .eq(eq), .gt(gt), .lt(lt));

endmodule