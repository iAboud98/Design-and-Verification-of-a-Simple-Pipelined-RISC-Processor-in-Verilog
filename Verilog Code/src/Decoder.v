module Decoder #(parameter N = 3, parameter WIDTH = (2**N)) (
    input  wire [N-1:0] in,
    output reg  [WIDTH-1:0] out
);

    integer i;

    always @(*) begin
        out = 0;
        for (i = 0; i < WIDTH; i = i + 1) begin
            if (i == in)
                out[i] = 1'b1;
        end
    end

endmodule
