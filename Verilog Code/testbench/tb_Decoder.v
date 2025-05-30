`include "../src/Decoder.v"
`timescale 1ns/1ps

module tb_Decoder;

    parameter N = 3;
    parameter WIDTH = (2**N);

    reg  [N-1:0] in;
    wire [WIDTH-1:0] out;

    Decoder #(N, WIDTH) uut (
        .in(in),
        .out(out)
    );

    integer i;

    initial begin
        $display("Time\tin\t\tout");
        $monitor("%0t\t%b\t%b", $time, in, out);

        for (i = 0; i < WIDTH; i = i + 1) begin
            in = i[N-1:0];  
            #10;
        end

        #10;
        $finish;
    end

endmodule
