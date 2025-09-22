vlib work
vmap work work

vcom -2008 ../src/addsub.vhd
vcom -2008 ../src/AND8B.vhd
vcom -2008 ../src/AOPDECODER.vhd
vcom -2008 ../src/AREG.vhd
vcom -2008 ../src/busmux21.vhd
vcom -2008 ../src/busmux31.vhd
vcom -2008 ../src/busmux41.vhd
vcom -2008 ../src/busmux51.vhd
vcom -2008 ../src/busmux61.vhd
vcom -2008 ../src/busmux71.vhd
vcom -2008 ../src/busmux313.vhd
vcom -2008 ../src/busmux318.vhd
vcom -2008 ../src/PREINSTDEC.vhd
vcom -2008 ../src/QDIVDEC.vhd
vcom -2008 ../src/RDIVDEC.vhd
vcom -2008 ../src/SDIVDEC.vhd
vcom -2008 ../src/dflipflop.vhd
vcom -2008 ../src/EXT.vhd
vcom -2008 ../src/Full_Adder.vhd
vcom -2008 ../src/MEMREG.vhd
vcom -2008 ../src/MEMDATAREG.vhd
vcom -2008 ../src/OR8B.vhd
vcom -2008 ../src/PCADDER.vhd
vcom -2008 ../src/PCEXT.vhd
vcom -2008 ../src/PC.vhd
vcom -2008 ../src/QREG.vhd
vcom -2008 ../src/RFregister.vhd
vcom -2008 ../src/RF.vhd
vcom -2008 ../src/SHLSHA.vhd
vcom -2008 ../src/TENADDER.vhd
vcom -2008 ../src/THREEADDER.vhd
vcom -2008 ../src/XOR8B.vhd
vcom -2008 ../src/ALU.vhd
vcom -2008 ../src/DIV.vhd
vcom -2008 ../src/INSTR_MEM.vhd
vcom -2008 ../src/DATA_MEM.vhd
vcom -2008 ../src/DATAPATH.vhd
vcom -2008 ../src/TOP.vhd
vcom -2008 tb_top.vhd

vsim -c -do "run 200 ns; quit" tb_top
