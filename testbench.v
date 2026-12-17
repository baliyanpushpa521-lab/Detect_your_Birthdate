
module tb_dob_sequence_detector;

    reg clk;
    reg rst;
    reg din;
    wire detected;

    dob_sequence_detector dut (
        .clk(clk),
        .rst(rst),
        .din(din),
        .detected(detected)
    );

    always #5 clk = ~clk;

    reg [19:0] random_stream;
    integer i;

    initial begin

        clk = 0;
        rst = 1;
        din = 0;

        #12;
        rst = 0;
      $dumpfile("dump.vcd");
      $dumpvars(0, tb_dob_sequence_detector);

        random_stream = 20'b10110100101101110010;

        $display("Time\tInput\tDetected");

        for (i = 19; i >= 0; i = i - 1) begin

            @(negedge clk);
            din = random_stream[i];

            @(posedge clk);
            #1;

            $display("%0t\t%b\t%b",
                     $time, din, detected);

        end

        #20;
        $finish;

    end

endmodule
