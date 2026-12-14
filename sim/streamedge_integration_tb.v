
`timescale 1ns/1ps

module streamedge_integration_tb;

    parameter IMAGE_WIDTH  = 16;
    parameter IMAGE_HEIGHT = 12;
    parameter PIPELINE_LATENCY = (2 * IMAGE_WIDTH) + 8;

    reg clk;
    reg rst;
    reg valid_in;
    reg [7:0] pixel_in;
    reg [10:0] threshold_in;

    wire filtered_valid;
    wire [7:0] filtered_pixel;
    wire window_valid;
    wire [7:0] p11, p12, p13;
    wire [7:0] p21, p22, p23;
    wire [7:0] p31, p32, p33;
    wire sobel_valid;
    wire [10:0] grad_mag;
    wire threshold_valid;
    wire threshold_edge;
    wire [7:0] threshold_pixel;

    integer i;
    integer window_count;
    integer edge_count;
    integer expected_windows;
    integer scenario;
    integer cycle_count;
    integer first_valid_cycle;
    integer first_output_cycle;
    integer measured_latency;
    integer uniform_edge_count;
    integer step_edge_count;
    integer failures;
    integer uniform_window_count;
    integer step_window_count;
    integer uniform_latency;
    integer step_latency;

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

    sobel_alu_pipelined sobel_stage (
        .clk(clk),
        .rst(rst),
        .valid_in(window_valid),
        .p11(p11), .p12(p12), .p13(p13),
        .p21(p21), .p22(p22), .p23(p23),
        .p31(p31), .p32(p32), .p33(p33),
        .valid_out(sobel_valid),
        .grad_mag(grad_mag)
    );

    threshold_out_ctrl threshold_stage (
        .clk(clk),
        .rst(rst),
        .valid_in(sobel_valid),
        .grad_mag(grad_mag),
        .threshold_in(threshold_in),
        .valid_out(threshold_valid),
        .edge_out(threshold_edge),
        .edge_pixel(threshold_pixel)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/streamedge_integration.vcd");
        $dumpvars(0, streamedge_integration_tb);
    end

    initial begin
        clk = 0;
        rst = 1;
        valid_in = 0;
        pixel_in = 0;
        threshold_in = 120;
        failures = 0;
        scenario = 0;
        uniform_edge_count = 0;
        step_edge_count = 0;
        uniform_window_count = 0;
        step_window_count = 0;
        expected_windows = (IMAGE_WIDTH - 2) * (IMAGE_HEIGHT - 2);

        // Scenario 1: uniform image with one noisy center pixel.
        reset_and_start();
        window_count = 0;
        edge_count = 0;
        cycle_count = 0;
        first_valid_cycle = 0;
        first_output_cycle = 0;
        scenario = 1;
        for (i = 0; i < IMAGE_WIDTH * IMAGE_HEIGHT; i = i + 1) begin
            @(negedge clk);
            valid_in = 1;
            if (i == ((IMAGE_HEIGHT / 2) * IMAGE_WIDTH + (IMAGE_WIDTH / 2)))
                pixel_in = 255;
            else
                pixel_in = 100;
        end
        @(negedge clk);
        valid_in = 0;
        pixel_in = 0;
        repeat (50) @(negedge clk);
        uniform_window_count = window_count;
        uniform_edge_count = edge_count;
        uniform_latency = measured_latency;

        // Scenario 2: sharp vertical step edge.
        reset_and_start();
        window_count = 0;
        edge_count = 0;
        cycle_count = 0;
        first_valid_cycle = 0;
        first_output_cycle = 0;
        scenario = 2;
        for (i = 0; i < IMAGE_WIDTH * IMAGE_HEIGHT; i = i + 1) begin
            @(negedge clk);
            valid_in = 1;
            if ((i % IMAGE_WIDTH) < (IMAGE_WIDTH / 2))
                pixel_in = 40;
            else
                pixel_in = 200;
        end
        @(negedge clk);
        valid_in = 0;
        pixel_in = 0;
        repeat (50) @(negedge clk);
        step_window_count = window_count;
        step_edge_count = edge_count;
        step_latency = measured_latency;

        if (uniform_window_count != expected_windows)
            failures = failures + 1;
        if (uniform_edge_count != 0)
            failures = failures + 1;
        if (uniform_latency != PIPELINE_LATENCY)
            failures = failures + 1;
        if (step_window_count != expected_windows)
            failures = failures + 1;
        if (step_edge_count != 20)
            failures = failures + 1;
        if (step_latency != PIPELINE_LATENCY)
            failures = failures + 1;

        $display("");
        $display("================================");
        $display("STREAMEDGE INTEGRATION REPORT");
        $display("Image size: %0d x %0d", IMAGE_WIDTH, IMAGE_HEIGHT);
        $display("Expected windows: %0d", expected_windows);
        $display("Uniform/noisy windows: %0d, edges: %0d",
                 uniform_window_count, uniform_edge_count);
        $display("Sharp-step windows: %0d, edges: %0d",
                 step_window_count, step_edge_count);
        $display("Expected latency: %0d cycles", PIPELINE_LATENCY);
        $display("Uniform latency: %0d cycles", uniform_latency);
        $display("Sharp-step latency: %0d cycles", step_latency);

        if (failures == 0)
            $display("RESULT: PASS");
        else
            $display("RESULT: FAIL (%0d checks failed)", failures);
        $display("================================");
        $finish;
    end

    task reset_and_start;
        begin
            @(negedge clk);
            rst = 1;
            valid_in = 0;
            pixel_in = 0;
            repeat (2) @(negedge clk);
            rst = 0;
        end
    endtask

    always @(posedge clk) begin
        #1;
        cycle_count = cycle_count + 1;
        if (valid_in && first_valid_cycle == 0)
            first_valid_cycle = cycle_count;
        if (threshold_valid && first_output_cycle == 0) begin
            first_output_cycle = cycle_count;
            measured_latency = first_output_cycle - first_valid_cycle + 1;
        end
        if (window_valid)
            window_count = window_count + 1;
        if (threshold_valid && threshold_edge)
            edge_count = edge_count + 1;
    end

endmodule
