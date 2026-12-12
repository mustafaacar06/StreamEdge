module sobel_alu_pipelined (
    input  wire        clk,
    input  wire        rst,
    input  wire        valid_in,

    input  wire [7:0]  p11, p12, p13,
    input  wire [7:0]  p21, p22, p23,
    input  wire [7:0]  p31, p32, p33,

    output reg         valid_out,
    output reg  [10:0] grad_mag
);

    reg signed [10:0] gx_reg;
    reg signed [10:0] gy_reg;
    reg               valid_s1;

    wire signed [10:0] gx_next;
    wire signed [10:0] gy_next;

    assign gx_next =
        ($signed({3'd0, p13}) + $signed({2'd0, p23, 1'b0}) + $signed({3'd0, p33})) -
        ($signed({3'd0, p11}) + $signed({2'd0, p21, 1'b0}) + $signed({3'd0, p31}));

    assign gy_next =
        ($signed({3'd0, p31}) + $signed({2'd0, p32, 1'b0}) + $signed({3'd0, p33})) -
        ($signed({3'd0, p11}) + $signed({2'd0, p12, 1'b0}) + $signed({3'd0, p13}));

    always @(posedge clk) begin
        if (rst) begin
            gx_reg   <= 11'sd0;
            gy_reg   <= 11'sd0;
            valid_s1 <= 1'b0;
        end else begin
            valid_s1 <= valid_in;
            if (valid_in) begin
                gx_reg <= gx_next;
                gy_reg <= gy_next;
            end
        end
    end

    reg [10:0] sum_reg;
    reg        valid_s2;

    wire [10:0] abs_gx;
    wire [10:0] abs_gy;

    assign abs_gx = gx_reg[10] ? (~gx_reg + 11'd1) : gx_reg;
    assign abs_gy = gy_reg[10] ? (~gy_reg + 11'd1) : gy_reg;

    always @(posedge clk) begin
        if (rst) begin
            sum_reg  <= 11'd0;
            valid_s2 <= 1'b0;
        end else begin
            valid_s2 <= valid_s1;
            if (valid_s1) begin
                sum_reg <= abs_gx + abs_gy;
            end
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            grad_mag  <= 11'd0;
            valid_out <= 1'b0;
        end else begin
            valid_out <= valid_s2;
            if (valid_s2) begin
                grad_mag <= sum_reg;
            end
        end
    end

endmodule
