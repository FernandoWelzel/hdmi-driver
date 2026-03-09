//Copyright (C)2014-2026 GOWIN Semiconductor Corporation.
//All rights reserved.
//File Title: Timing Constraints file
//Tool Version: V1.9.11.03 Education 
//Created Time: 2026-03-08 15:43:40
create_clock -name main_clk -period 1000 -waveform {0 500} [get_ports {clk}]
