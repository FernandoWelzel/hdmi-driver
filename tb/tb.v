`timescale 1ns/1ns

module tb;

// Global signals
reg clk_25_175;
reg clk_125_875;
reg rst_n;

// DVI signals
reg I_rst_n;
reg tmds_clk_p;
reg tmds_clk_n;
reg [2:0] tmds_data_p;
reg [2:0] tmds_data_n;

// Output DVI signals
reg O_pll_lock;
reg [3:0] O_pll_phase;
reg O_pll_phase_lock;
reg O_rgb_clk;
reg O_rgb_vs;
reg O_rgb_hs;
reg O_rgb_de;
reg [7:0] O_rgb_r;
reg [7:0] O_rgb_g;
reg [7:0] O_rgb_b;

always #20 clk_25_175 = ~clk_25_175;  // 25 MHz clock
always #4 clk_125_875 = ~clk_125_875; // 125 MHz clock

// HDMI driver test
hdmi_driver hdmi_driver_inst (
    .rst_n(rst_n), //input rst_n
    .clk_25_175(clk_25_175), //input clk_25_175
    .clk_125_875(clk_125_875), //input clk_125_875
    .O_tmds_clk_p(tmds_clk_p), //output tmds_clk_p
    .O_tmds_clk_n(tmds_clk_n), //output tmds_clk_n
    .O_tmds_data_p(tmds_data_p), //output tmds_data_p
    .O_tmds_data_n(tmds_data_n)  //output tmds_data_n
);

DVI_RX_Top DVI_RX_inst(
    .I_rst_n(I_rst_n), //input I_rst_n
    .I_tmds_clk_p(tmds_clk_p), //input I_tmds_clk_p
    .I_tmds_clk_n(tmds_clk_n), //input I_tmds_clk_n
    .I_tmds_data_p(tmds_data_p), //input [2:0] I_tmds_data_p
    .I_tmds_data_n(tmds_data_n), //input [2:0] I_tmds_data_n
    .O_pll_lock(O_pll_lock), //output O_pll_lock
    .O_pll_phase(O_pll_phase), //output [3:0] O_pll_phase
    .O_pll_phase_lock(O_pll_phase_lock), //output O_pll_phase_lock
    .O_rgb_clk(O_rgb_clk), //output O_rgb_clk
    .O_rgb_vs(O_rgb_vs), //output O_rgb_vs
    .O_rgb_hs(O_rgb_hs), //output O_rgb_hs
    .O_rgb_de(O_rgb_de), //output O_rgb_de
    .O_rgb_r(O_rgb_r), //output [7:0] O_rgb_r
    .O_rgb_g(O_rgb_g), //output [7:0] O_rgb_g
    .O_rgb_b(O_rgb_b) //output [7:0] O_rgb_b
);

GSR GSR();   // global reset for Gowin primitives

// Assignments for DVI_RX_Top
assign I_rst_n = rst_n;

initial begin
    // Initialize signals
    clk_25_175 = 0;
    clk_125_875 = 0;
    rst_n = 0;

    // Release reset after some time
    #100 rst_n = 1;

    // Run the simulation for a while
    #100000 $finish;
end

initial begin
    $dumpfile("sim.vcd");
    $dumpvars(0, tb);
end

endmodule