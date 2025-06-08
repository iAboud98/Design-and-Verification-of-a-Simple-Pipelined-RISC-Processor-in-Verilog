`timescale 1ns/1ps
`include "../src/Kill_Detection.v" 

module tb_Kill_Detection;

    reg [5:0] OPCode;
    reg Zero, GT, LT;
    wire kill;

    Kill_Detection uut (
        .OPCode(OPCode),
        .Zero(Zero),
        .GT(GT),
        .LT(LT),
        .kill(kill)
    );

    initial begin
        $display("Time\tOPCode\tZero\tGT\tLT\tKill");
        $display("------------------------------------------------------");

        // Test 1: OPCode 001111 (unconditional kill)
        OPCode = 6'b001111; Zero = 0; GT = 0; LT = 0;
        #5 $display("%0dns\t%06b\t%b\t%b\t%b\t%b", $time, OPCode, Zero, GT, LT, kill);

        // Test 2: OPCode 001110 (unconditional kill)
        OPCode = 6'b001110; Zero = 1; GT = 1; LT = 1;
        #5 $display("%0dns\t%06b\t%b\t%b\t%b\t%b", $time, OPCode, Zero, GT, LT, kill);

        // Test 3: OPCode 001101 (unconditional kill)
        OPCode = 6'b001101; Zero = 1; GT = 0; LT = 0;
        #5 $display("%0dns\t%06b\t%b\t%b\t%b\t%b", $time, OPCode, Zero, GT, LT, kill);

        // Test 4: OPCode 001100, LT = 1 (kill)
        OPCode = 6'b001100; Zero = 0; GT = 0; LT = 1;
        #5 $display("%0dns\t%06b\t%b\t%b\t%b\t%b", $time, OPCode, Zero, GT, LT, kill);

        // Test 5: OPCode 001100, LT = 0 (no kill)
        OPCode = 6'b001100; Zero = 0; GT = 1; LT = 0;
        #5 $display("%0dns\t%06b\t%b\t%b\t%b\t%b", $time, OPCode, Zero, GT, LT, kill);

        // Test 6: OPCode 001011, GT = 1 (kill)
        OPCode = 6'b001011; Zero = 0; GT = 1; LT = 0;
        #5 $display("%0dns\t%06b\t%b\t%b\t%b\t%b", $time, OPCode, Zero, GT, LT, kill);

        // Test 7: OPCode 001011, GT = 0 (no kill)
        OPCode = 6'b001011; Zero = 0; GT = 0; LT = 1;
        #5 $display("%0dns\t%06b\t%b\t%b\t%b\t%b", $time, OPCode, Zero, GT, LT, kill);

        // Test 8: OPCode 001010, Zero = 1 (kill)
        OPCode = 6'b001010; Zero = 1; GT = 0; LT = 0;
        #5 $display("%0dns\t%06b\t%b\t%b\t%b\t%b", $time, OPCode, Zero, GT, LT, kill);

        // Test 9: OPCode 001010, Zero = 0 (no kill)
        OPCode = 6'b001010; Zero = 0; GT = 1; LT = 1;
        #5 $display("%0dns\t%06b\t%b\t%b\t%b\t%b", $time, OPCode, Zero, GT, LT, kill);

        // Test 10: Default case (e.g., 000000) => no kill
        OPCode = 6'b000000; Zero = 0; GT = 0; LT = 0;
        #5 $display("%0dns\t%06b\t%b\t%b\t%b\t%b", $time, OPCode, Zero, GT, LT, kill);

        $finish;
    end

endmodule
