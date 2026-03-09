# Simple Icarus verilog Makefile
all:
	iverilog -g2012 src/gowin_prom/gowin_prom.v src/dvi_tx/dvi_tx_sim.v src/dvi_rx/dvi_rx_sim.v src/vendor/prim_sim.v src/hdmi_driver.v tb/tb.v -s tb -o sim.out
	./sim.out
