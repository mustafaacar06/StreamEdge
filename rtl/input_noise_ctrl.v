module input_noise_ctrl #(
    parameter integer IMAGE_WIDTH = 5
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       valid_in,
    input  wire [7:0] pixel_in,
    output reg        valid_out,
    output reg  [7:0] pixel_out
);

    localparam integer COLUMN_BITS =
        (IMAGE_WIDTH > 1) ? $clog2(IMAGE_WIDTH) : 1;

    reg [COLUMN_BITS-1:0] column;
    reg [7:0] previous_pixel;
    reg [7:0] older_pixel;

    wire [7:0] filtered_pixel;

    noise_filter filter_unit (
        .a(older_pixel),
        .b(previous_pixel),
        .c(pixel_in),
        .result(filtered_pixel)
    );

    always @(posedge clk) begin
        if (rst) begin
            column         <= 0;
            previous_pixel <= 0;
            older_pixel    <= 0;
            pixel_out      <= 0;
            valid_out      <= 0;
        end else begin
            valid_out <= valid_in;

            if (valid_in) begin
                if (column < 2)
                    pixel_out <= pixel_in;
                else
                    pixel_out <= filtered_pixel;

                older_pixel    <= previous_pixel;
                previous_pixel <= pixel_in;

                if (column == IMAGE_WIDTH - 1)
                    column <= 0;
                else
                    column <= column + 1'b1;
            end
        end
    end

endmodule


module noise_filter (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [7:0] c,
    output reg  [7:0] result
);

    always @* begin
        if (a <= b) begin
            if (b <= c)
                result = b;
            else if (a <= c)
                result = c;
            else
                result = a;
        end else begin
            if (a <= c)
                result = a;
            else if (b <= c)
                result = c;
            else
                result = b;
        end
    end

endmodule