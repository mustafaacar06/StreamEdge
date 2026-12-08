`timescale 1ns/1ps

module input_noise_tb;

    reg clk;
    reg rst;
    reg valid_in;
    reg [7:0] pixel_in;

    wire valid_out;
    wire [7:0] pixel_out;

    reg [7:0] flat_pixels [0:24];
    reg [7:0] noisy_pixels [0:24];

    integer i;

    input_noise_ctrl #(
        .IMAGE_WIDTH(5)
    ) dut (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),
        .pixel_in(pixel_in),
        .valid_out(valid_out),
        .pixel_out(pixel_out)
    );

    always #5 clk = ~clk;

    task reset_device;
        begin
            @(negedge clk);
            rst = 1;
            valid_in = 0;
            pixel_in = 0;

            @(posedge clk);
            #1;
            if (valid_out !== 1'b0 || pixel_out !== 8'd0)
                $fatal(1, "FAIL: reset did not clear the outputs");

            @(negedge clk);
            rst = 0;
        end
    endtask

    task check_cycle;
        input send_valid;
        input [7:0] value;
        input [7:0] expected;
        begin
            @(negedge clk);
            valid_in = send_valid;
            pixel_in = value;

            @(posedge clk);
            #1;

            if (valid_out !== send_valid)
                $fatal(1, "FAIL at %0t: valid_out=%b expected=%b",
                       $time, valid_out, send_valid);

            if (send_valid && pixel_out !== expected)
                $fatal(1, "FAIL at %0t: input=%0d output=%0d expected=%0d",
                       $time, value, pixel_out, expected);
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        valid_in = 0;
        pixel_in = 0;

        $dumpfile("sim/input_noise.vcd");
        $dumpvars(0, input_noise_tb);

        $readmemh("sim/data/flat.mem", flat_pixels);
        $readmemh("sim/data/noisy.mem", noisy_pixels);

        for (i = 0; i < 25; i = i + 1) begin
            if (flat_pixels[i] !== 8'd100)
                $fatal(1, "FAIL: unexpected flat.mem value at index %0d", i);

            if (noisy_pixels[i] !== ((i == 12) ? 8'd255 : 8'd100))
                $fatal(1, "FAIL: unexpected noisy.mem value at index %0d", i);
        end

        reset_device;
        for (i = 0; i < 25; i = i + 1)
            check_cycle(1, flat_pixels[i], 8'd100);
        $display("PASS: flat image");

        reset_device;
        for (i = 0; i < 25; i = i + 1)
            check_cycle(1, noisy_pixels[i], 8'd100);
        $display("PASS: noisy image");

        reset_device;
        check_cycle(1, 8'd10,  8'd10);
        check_cycle(1, 8'd90,  8'd90);
        check_cycle(0, 8'd250, 8'd0);
        check_cycle(1, 8'd30,  8'd30);
        check_cycle(1, 8'd20,  8'd30);
        check_cycle(1, 8'd80,  8'd30);
        check_cycle(1, 8'd200, 8'd200);
        check_cycle(1, 8'd40,  8'd40);
        $display("PASS: valid gap and new row");

        $display("ALL TESTS PASSED");
        $finish;
    end

endmodule