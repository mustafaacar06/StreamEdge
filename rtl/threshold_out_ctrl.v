module threshold_out_ctrl (
    input  wire        clk,
    input  wire        rst,
    input  wire        valid_in,
    input  wire [10:0] grad_mag,
    input  wire [10:0] threshold_in,

    output reg        valid_out,
    output reg        edge_out,
    output reg [7:0]  edge_pixel
);

    always @(posedge clk) begin
        if (rst) begin
            valid_out  <= 1'b0;
            edge_out   <= 1'b0;
            edge_pixel <= 8'd0;
        end else begin
            valid_out <= valid_in;

            if (valid_in) begin
                edge_out <= (grad_mag >= threshold_in);

                if (grad_mag >= threshold_in)
                    edge_pixel <= 8'd255;
                else
                    edge_pixel <= 8'd0;
            end
        end
    end

endmodule
