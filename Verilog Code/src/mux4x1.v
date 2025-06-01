module mux4x1 #(parameter N = 32)(
    input  wire [N-1:0] a,
    input  wire [N-1:0] b,
    input  wire [N-1:0] c,
    input  wire [N-1:0] d,
    input  wire [1:0] sel,
    output reg  [N-1:0] y
);

    always @(*) begin
        if (sel == 2'b00)
            y = a;
        else if (sel == 2'b01)
            y = b;
        else if (sel == 2'b10)
            y = c;
        else 
            y = d;
    end

endmodule
