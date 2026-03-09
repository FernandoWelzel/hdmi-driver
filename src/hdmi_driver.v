module hdmi_driver #(
    // Horizontal timing parameters
    parameter H_VISIBLE = 640,
    parameter H_FRONT   = 16,
    parameter H_SYNC    = 96,
    parameter H_BACK    = 48,
    parameter H_TOTAL   = 800,

    // Vertical timing parameters
    parameter V_VISIBLE = 480,
    parameter V_FRONT   = 10,
    parameter V_SYNC    = 2,
    parameter V_BACK    = 33,
    parameter V_TOTAL   = 525,

    parameter LOG2_H_TOTAL = 10, // log2(H_BACK)
    parameter LOG2_V_TOTAL = 10 // log2(V_TOTAL)
)(
    // Inputs
    input rst_n,
    input clk_25_175,
    input clk_125_875,

    // Outputs
    output O_tmds_clk_p,
    output O_tmds_clk_n,
    output [2:0] O_tmds_data_p,
    output [2:0] O_tmds_data_n
);

// Internal signals - ROM values
reg [13:0] ad;
reg [23:0] dout;
reg oce;
reg ce;
reg reset;

// Internal signals - DVI_TX_Top
reg I_serial_clk;
reg I_rst_n;
reg I_rgb_clk;
reg I_rgb_vs;
reg I_rgb_hs;
reg I_rgb_de;
reg [7:0] I_rgb_r;
reg [7:0] I_rgb_g;
reg [7:0] I_rgb_b;

// Internal signals - Control logic
reg [2:0] rgb_counter;

reg [LOG2_H_TOTAL-1:0] horizontal_counter;
reg [LOG2_V_TOTAL-1:0] vertical_counter;

// Initialization
always @(posedge clk_25_175) begin
    if (!rst_n) begin
        // Initializing
        ad = 0;
        horizontal_counter = 0;
        vertical_counter = 0;
    end
    else begin
        // Horizontal
        horizontal_counter = horizontal_counter + 1;

        if (horizontal_counter == H_TOTAL - 1) begin
            vertical_counter = vertical_counter + 1;
            horizontal_counter = 0;
        end

        if (vertical_counter == V_TOTAL - 1) begin
            vertical_counter = 0;
        end

        // Address generation for ROM
        if (horizontal_counter < H_VISIBLE) begin
            ad = ad + 1;
        end
    end
end

// Instantion of pROM and DVI_TX_Top
Gowin_pROM pROM_inst(
    .dout(dout), //output [23:0] dout
    .clk(clk_125_875), //input clk
    .oce(oce), //input oce
    .ce(ce), //input ce
    .reset(reset), //input reset
    .ad(ad) //input [13:0] ad
);

DVI_TX_Top DIV_TX_inst(
    .I_serial_clk(I_serial_clk), //input I_serial_clk
    .I_rst_n(I_rst_n), //input I_rst_n
    .I_rgb_clk(I_rgb_clk), //input I_rgb_clk
    .I_rgb_vs(I_rgb_vs), //input I_rgb_vs
    .I_rgb_hs(I_rgb_hs), //input I_rgb_hs
    .I_rgb_de(I_rgb_de), //input I_rgb_de
    .I_rgb_r(I_rgb_r), //input [7:0] I_rgb_r
    .I_rgb_g(I_rgb_g), //input [7:0] I_rgb_g
    .I_rgb_b(I_rgb_b), //input [7:0] I_rgb_b
    .O_tmds_clk_p(O_tmds_clk_p), //output O_tmds_clk_p
    .O_tmds_clk_n(O_tmds_clk_n), //output O_tmds_clk_n
    .O_tmds_data_p(O_tmds_data_p), //output [2:0] O_tmds_data_p
    .O_tmds_data_n(O_tmds_data_n) //output [2:0] O_tmds_data_n
);

// Assigment for sync pixels and data enable
assign I_rgb_hs = (horizontal_counter < H_VISIBLE + H_FRONT) ? 0 :
                    (horizontal_counter < H_VISIBLE + H_FRONT + H_SYNC) ? 1 : 0;
assign I_rgb_vs = (vertical_counter < V_VISIBLE + V_FRONT) ? 0 :
                    (vertical_counter < V_VISIBLE + V_FRONT + V_SYNC) ? 1 : 0;
assign I_rgb_de = (horizontal_counter < H_VISIBLE) && (vertical_counter < V_VISIBLE);

// Assignments for ROM
assign reset = !rst_n;
assign oce = 1;
assign ce = 1;

// Assignments for DVI_TX
assign I_serial_clk = clk_125_875;
assign I_rgb_clk = clk_25_175;
assign I_rst_n = rst_n;

assign I_rgb_r = dout[23:16];
assign I_rgb_g = dout[15:8];
assign I_rgb_b = dout[7:0];

endmodule
