
`timescale 1ns/1ps

module window_tb;

    parameter IMAGE_WIDTH = 8;
    parameter IMAGE_HEIGHT = 5;

    reg clk;
    reg rst;
    reg valid_in;
    reg [7:0] pixel_in;

    wire valid_out;

    wire [7:0] p11, p12, p13;
    wire [7:0] p21, p22, p23;
    wire [7:0] p31, p32, p33;

    integer i;
    integer window_count;
    integer expected_windows;

    line_window_3x3 #(
        .IMAGE_WIDTH(IMAGE_WIDTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),
        .pixel_in(pixel_in),
        .valid_out(valid_out),

        .p11(p11), .p12(p12), .p13(p13),
        .p21(p21), .p22(p22), .p23(p23),
        .p31(p31), .p32(p32), .p33(p33)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Waveform generation
    initial begin
        $dumpfile("sim/window_waveform.vcd");
        $dumpvars(0, window_tb);
    end

    // Test procedure
    initial begin

        clk = 0;
        rst = 1;
        valid_in = 0;
        pixel_in = 0;

        window_count = 0;

        expected_windows =
            (IMAGE_WIDTH - 2) * (IMAGE_HEIGHT - 2);

        #20;
        rst = 0;

        // Send image pixels with occasional valid_in gaps
        for (i = 1; i <= IMAGE_WIDTH * IMAGE_HEIGHT; i = i + 1) begin

            @(negedge clk);
            valid_in = 1;
            pixel_in = i;

            // Insert one idle cycle after every 5 pixels
            if (i % 5 == 0) begin
                @(negedge clk);
                valid_in = 0;
                pixel_in = 0;
            end

        end

        // Stop input stream
        @(negedge clk);
        valid_in = 0;
        pixel_in = 0;

        // Wait for final outputs
        #20;

        $display("================================");
        $display("STREAMEDGE GAP TEST REPORT");
        $display("Image size: %0d x %0d",
                 IMAGE_WIDTH, IMAGE_HEIGHT);
        $display("Expected windows: %0d",
                 expected_windows);
        $display("Actual windows: %0d",
                 window_count);

        if (window_count == expected_windows)
            $display("RESULT: PASS");
        else
            $display("RESULT: FAIL");

        $display("================================");

        $finish;
    end

    // Count and display valid windows
    always @(posedge clk) begin
        #1;

        if (valid_out) begin
            window_count = window_count + 1;

            $display("--------------------------------");
            $display("WINDOW %0d", window_count);
            $display("%d %d %d", p11, p12, p13);
            $display("%d %d %d", p21, p22, p23);
            $display("%d %d %d", p31, p32, p33);
        end
    end

endmodule
