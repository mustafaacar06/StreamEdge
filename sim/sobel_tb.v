`timescale 1ns/1ps

module sobel_tb;

    reg         clk;
    reg         rst;
    reg         valid_in;

    reg  [7:0]  p11, p12, p13;
    reg  [7:0]  p21, p22, p23;
    reg  [7:0]  p31, p32, p33;

    wire        valid_out;
    wire [10:0] grad_mag;

    sobel_alu_pipelined dut (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),
        .p11(p11), .p12(p12), .p13(p13),
        .p21(p21), .p22(p22), .p23(p23),
        .p31(p31), .p32(p32), .p33(p33),
        .valid_out(valid_out),
        .grad_mag(grad_mag)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/sobel_alu.vcd");
        $dumpvars(0, sobel_tb);
    end

    initial begin
        clk = 0;
        rst = 1;
        valid_in = 0;

        p11 = 0; p12 = 0; p13 = 0;
        p21 = 0; p22 = 0; p23 = 0;
        p31 = 0; p32 = 0; p33 = 0;

        #20;
        @(negedge clk);
        rst = 0;

        @(negedge clk);
        valid_in = 1;
        p11 = 100; p12 = 100; p13 = 100;
        p21 = 100; p22 = 100; p23 = 100;
        p31 = 100; p32 = 100; p33 = 100;

        @(negedge clk);
        valid_in = 1;
        p11 = 20;  p12 = 100; p13 = 180;
        p21 = 20;  p22 = 100; p23 = 180;
        p31 = 20;  p32 = 100; p33 = 180;

        @(negedge clk);
        valid_in = 1;
        p11 = 40;  p12 = 40;  p13 = 40;
        p21 = 100; p22 = 100; p23 = 100;
        p31 = 140; p32 = 140; p33 = 140;

        @(negedge clk);
        valid_in = 0;
        p11 = 255; p12 = 255; p13 = 255;
        p21 = 0;   p22 = 0;   p23 = 0;
        p31 = 0;   p32 = 0;   p33 = 0;

        repeat (5) @(negedge clk);

        $display("SOBEL PIPELINE TEST TAMAMLANDI");
        $finish;
    end

    always @(posedge clk) begin
        #1;
        if (valid_out) begin
            $display("t=%0t ns | valid_out=%b | grad_mag=%0d", $time, valid_out, grad_mag);
        end
    end

endmodule
