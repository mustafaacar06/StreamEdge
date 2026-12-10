
module line_window_3x3 #(
    parameter integer IMAGE_WIDTH = 5
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       valid_in,
    input  wire [7:0] pixel_in,

    output reg        valid_out,

    output reg [7:0] p11,
    output reg [7:0] p12,
    output reg [7:0] p13,

    output reg [7:0] p21,
    output reg [7:0] p22,
    output reg [7:0] p23,

    output reg [7:0] p31,
    output reg [7:0] p32,
    output reg [7:0] p33
);

    // Two line buffers
    reg [7:0] line1_reg [0:IMAGE_WIDTH-1];
    reg [7:0] line2_reg [0:IMAGE_WIDTH-1];

    // Position counters
    integer column;
    integer row;

    integer i;

    always @(posedge clk) begin

        if (rst) begin

            column <= 0;
            row <= 0;
            valid_out <= 0;

            p11 <= 0; p12 <= 0; p13 <= 0;
            p21 <= 0; p22 <= 0; p23 <= 0;
            p31 <= 0; p32 <= 0; p33 <= 0;

            for (i = 0; i < IMAGE_WIDTH; i = i + 1) begin
                line1_reg[i] <= 0;
                line2_reg[i] <= 0;
            end

        end else begin

            valid_out <= 0;

            if (valid_in) begin

                // Update line buffers
                line2_reg[column] <= line1_reg[column];
                line1_reg[column] <= pixel_in;

                // Shift window horizontally
                p11 <= p12;
                p12 <= p13;
                p13 <= line2_reg[column];

                p21 <= p22;
                p22 <= p23;
                p23 <= line1_reg[column];

                p31 <= p32;
                p32 <= p33;
                p33 <= pixel_in;

                // Valid window condition
                if ((row >= 2) && (column >= 2))
                    valid_out <= 1;

                // Update column and row counters
                if (column == IMAGE_WIDTH - 1) begin
                    column <= 0;
                    row <= row + 1;
                end else begin
                    column <= column + 1;
                end

            end
        end
    end

endmodule
