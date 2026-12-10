
`timescale 1ns/1ps

module streamedge_integration_tb;

    parameter IMAGE_WIDTH  = 5;
    parameter IMAGE_HEIGHT = 5;

    reg clk;
    reg rst;
    reg valid_in;
    reg [7:0] pixel_in;

    wire filtered_valid;
    wire [7:0] filtered_pixel;

    wire window_valid;

    wire [7:0] p11, p12, p13;
    wire [7:0] p21, p22, p23;
    wire [7:0] p31, p32, p33;

    integer i;
    integer window_count;
    integer mismatch_count;
    integer expected_windows;

    // Stage 1: Noise filter
    input_noise_ctrl #(
        .IMAGE_WIDTH(IMAGE_WIDTH)
    ) noise_stage (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),
        .pixel_in(pixel_in),
        .valid_out(filtered_valid),
        .pixel_out(filtered_pixel)
    );

    // Stage 2: 3x3 sliding window
    line_window_3x3 #(
        .IMAGE_WIDTH(IMAGE_WIDTH)
    ) window_stage (
        .clk(clk),
        .rst(rst),
        .valid_in(filtered_valid),
        .pixel_in(filtered_pixel),
        .valid_out(window_valid),
        .p11(p11), .p12(p12), .p13(p13),
        .p21(p21), .p22(p22), .p23(p23),
        .p31(p31), .p32(p32), .p33(p33)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Waveform generation
    initial begin
        $dumpfile("sim/streamedge_integration.vcd");
        $dumpvars(0, streamedge_integration_tb);
    end

    // Test procedure
    initial begin

        clk = 0;
        rst = 1;
        valid_in = 0;
        pixel_in = 0;

        window_count = 0;
        mismatch_count = 0;

        expected_windows =
            (IMAGE_WIDTH - 2) * (IMAGE_HEIGHT - 2);

        #20;
        rst = 0;

        // Send 5x5 noisy image
        for (i = 1; i <= IMAGE_WIDTH * IMAGE_HEIGHT; i = i + 1) begin

            @(negedge clk);
            valid_in = 1;

            // Center pixel is noisy (255).
            // All other pixels are 100.
            if (i == 13)
                pixel_in = 255;
            else
                pixel_in = 100;

            // Insert idle cycles after each row
            if (i % IMAGE_WIDTH == 0) begin
                @(negedge clk);
                valid_in = 0;
                pixel_in = 0;
            end

        end

        // Stop input
        @(negedge clk);
        valid_in = 0;
        pixel_in = 0;

        // Allow pipeline to finish
        repeat (5) @(negedge clk);

        $display("");
        $display("================================");
        $display("STREAMEDGE INTEGRATION REPORT");
        $display("Image size: %0d x %0d",
                 IMAGE_WIDTH, IMAGE_HEIGHT);
        $display("Expected windows: %0d",
                 expected_windows);
        $display("Actual windows: %0d",
                 window_count);
        $display("Value mismatches: %0d",
                 mismatch_count);

        if ((window_count == expected_windows) &&
            (mismatch_count == 0))
            $display("RESULT: PASS");
        else
            $display("RESULT: FAIL");

        $display("================================");

        $finish;
    end

    // Check every generated window
    always @(posedge clk) begin
        #1;

        if (window_valid) begin

            window_count = window_count + 1;

            $display("--------------------------------");
            $display("INTEGRATED WINDOW %0d", window_count);
            $display("%d %d %d", p11, p12, p13);
            $display("%d %d %d", p21, p22, p23);
            $display("%d %d %d", p31, p32, p33);

            // Python reference expects all values to be 100
            if (
                p11 !== 100 || p12 !== 100 || p13 !== 100 ||
                p21 !== 100 || p22 !== 100 || p23 !== 100 ||
                p31 !== 100 || p32 !== 100 || p33 !== 100
            ) begin
                mismatch_count = mismatch_count + 1;
                $display("ERROR: Window values do not match!");
            end

        end
    end

endmodule
