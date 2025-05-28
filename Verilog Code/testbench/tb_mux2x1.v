`include "../src/mux2x1.v"

module tb_mux2x1;

    reg a, b, sel;
    wire y;

    // make an instance of the mux2x1 module
    mux2x1 uut (
        .a(a),
        .b(b),
        .sel(sel),
        .y(y)
    );

    initial begin
        $display("a b sel | y");
        $display("--------|--");

        a = 1; b = 0; sel = 0; #10; $display("%b %b  %b  | %b", a, b, sel, y);
        a = 0; b = 1; sel = 0; #10; $display("%b %b  %b  | %b", a, b, sel, y);
        a = 1; b = 0; sel = 1; #10; $display("%b %b  %b  | %b", a, b, sel, y);
        a = 1; b = 1; sel = 1; #10; $display("%b %b  %b  | %b", a, b, sel, y);

        $finish;
    end

endmodule