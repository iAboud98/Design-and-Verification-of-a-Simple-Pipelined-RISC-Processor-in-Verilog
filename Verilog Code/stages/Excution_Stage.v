`include "src/ALU.v"

// `include "../src/ALU.v"


module Excution_Stage(
    input   [1:0] ALUOp,
    input   [31:0] ALU_A,
    input   [31:0] ALU_B,

    output  [31:0] ALU_result
);

    ALU alu (.A(ALU_A), .B(ALU_B), .ALUop(ALUOp), .OUT(ALU_result), .Z(), .LT(), .GT());

endmodule
