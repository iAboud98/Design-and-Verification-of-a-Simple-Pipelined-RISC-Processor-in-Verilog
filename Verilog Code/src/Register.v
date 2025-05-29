module Register #(parameter N = 32)(
    input wire clk,
    input wire en,
    input wire [N-1:0] d,
    output reg [N-1:0] q
);

    always @(posedge clk) begin
        if (en)
            q <= d;
    end

endmodule
