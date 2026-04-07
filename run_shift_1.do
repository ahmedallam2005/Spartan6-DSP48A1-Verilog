vlib work      
vlog gray_mux.v DSP_tb.v DSP.v
vsim -voptargs=+acc work.DSP_tb
add wave *
run -all
#quit -sim