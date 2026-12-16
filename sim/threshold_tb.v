`timescale 1ns/1ps

module threshold_tb;

    reg        clk;
    reg        rst;
    reg        valid_in;
    reg [10:0] grad_mag;
    reg [10:0] threshold_in;

    wire        valid_out;
    wire        edge_out;
    wire [7:0]  edge_pixel;

    integer pass_count;
    integer fail_count;

    threshold_out_ctrl dut (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),
        .grad_mag(grad_mag),
        .threshold_in(threshold_in),
        .valid_out(valid_out),
        .edge_out(edge_out),
        .edge_pixel(edge_pixel)
    );

    always #5 clk = ~clk;

    task check;
        input condition;
        input [8*80-1:0] description;
        begin
            if (condition) begin
                pass_count = pass_count + 1;
                $display("PASS: %0s", description);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL: %0s", description);
            end
        end
    endtask

    initial begin
        $dumpfile("sim/threshold.vcd");
        $dumpvars(0, threshold_tb);

        clk = 0;
        rst = 1;
        valid_in = 0;
        grad_mag = 0;
        threshold_in = 20;
        pass_count = 0;
        fail_count = 0;

        repeat (2) @(posedge clk);
        #1;
        check(valid_out === 1'b0 && edge_out === 1'b0 &&
              edge_pixel === 8'd0,
              "reset clears registered outputs");

        @(negedge clk);
        rst = 0;
        valid_in = 0;
        grad_mag = 11'd500;
        threshold_in = 11'd20;

        @(posedge clk);
        #1;
        check(valid_out === 1'b0,
              "idle valid_in produces valid_out=0");

        @(negedge clk);
        valid_in = 1;
        threshold_in = 20;
        grad_mag = 20;

        @(posedge clk);
        #1;
        check(valid_out === 1'b1 && edge_out === 1'b1 &&
              edge_pixel === 8'd255,
              "low threshold 20 accepts equality");

        @(negedge clk);
        valid_in = 1;
        threshold_in = 120;
        grad_mag = 119;
        @(posedge clk);
        #1;
        check(valid_out === 1'b1 && edge_out === 1'b0 &&
              edge_pixel === 8'd0,
              "medium threshold 120 rejects 119");

        @(negedge clk);
        threshold_in = 120;
        grad_mag = 120;
        @(posedge clk);
        #1;
        check(edge_out === 1'b1 && edge_pixel === 8'd255,
              "medium threshold 120 accepts equality");

        @(negedge clk);
        threshold_in = 280;
        grad_mag = 279;
        @(posedge clk);
        #1;
        check(edge_out === 1'b0 && edge_pixel === 8'd0,
              "high threshold 280 rejects 279");

        @(negedge clk);
        threshold_in = 280;
        grad_mag = 280;
        @(posedge clk);
        #1;
        check(edge_out === 1'b1 && edge_pixel === 8'd255,
              "high threshold 280 accepts equality");

        @(negedge clk);
        valid_in = 0;
        threshold_in = 20;
        grad_mag = 0;
        @(posedge clk);
        #1;
        check(valid_out === 1'b0,
              "valid_out tracks idle cycle");

        $display("================================");
        $display("THRESHOLD TEST SUMMARY");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);
        if (fail_count == 0)
            $display("RESULT: PASS");
        else
            $display("RESULT: FAIL");
        $display("================================");
        $finish;
    end

endmodule
