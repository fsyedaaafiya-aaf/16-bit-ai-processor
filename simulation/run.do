# Run from repository root in ModelSim: do simulation/run.do
if {![file exists work]} {vlib work}
vcom -93 rtl/ALUP.vhd rtl/controlUnit.vhd rtl/data_ram.vhd rtl/instruction_rom.vhd rtl/register_file.vhd rtl/relu_unit.vhd rtl/vadd_unit.vhd rtl/dot_unit.vhd rtl/ProcessorF.vhd
vcom -93 testbenches/tb_dot.vhd testbenches/tb_relu.vhd testbenches/tb_vadd.vhd testbenches/tb_ProcessorF.vhd
foreach tb {tb_dot tb_relu tb_vadd tb_ProcessorF} {
    vsim work.$tb
    run 2 us
    quit -sim
}
