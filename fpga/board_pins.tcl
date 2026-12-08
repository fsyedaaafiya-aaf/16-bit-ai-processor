# Pin assignments for board_top on the Terasic DE1 (Cyclone II EP2C20F484C7).
# Checked line by line against the Altera "Cyclone II FPGA Starter Development Board
# Reference Manual" (Oct 2006): Tables 2-9 (clock), 2-10 (KEY), 2-11 (SW), 2-12 (LEDG),
# 2-13 (HEX0-HEX3). All 51 pins match.
#
# Use: Quartus -> Tools -> Tcl Scripts... -> board_pins.tcl -> Run
#      (or paste the lines into the project's .qsf file, keeping the "set_location_assignment" form)

set_global_assignment -name FAMILY "Cyclone II"
set_global_assignment -name DEVICE EP2C20F484C7
set_global_assignment -name TOP_LEVEL_ENTITY board_top

set_location_assignment PIN_L1  -to CLOCK_50

# Buttons KEY0..KEY3 (KEY0 = reset, KEY1 = step)
set_location_assignment PIN_R22 -to KEY[0]
set_location_assignment PIN_R21 -to KEY[1]
set_location_assignment PIN_T22 -to KEY[2]
set_location_assignment PIN_T21 -to KEY[3]

# Switches SW0..SW9 (SW9 = auto run, SW1:0 = display select)
set_location_assignment PIN_L22 -to SW[0]
set_location_assignment PIN_L21 -to SW[1]
set_location_assignment PIN_M22 -to SW[2]
set_location_assignment PIN_V12 -to SW[3]
set_location_assignment PIN_W12 -to SW[4]
set_location_assignment PIN_U12 -to SW[5]
set_location_assignment PIN_U11 -to SW[6]
set_location_assignment PIN_M2  -to SW[7]
set_location_assignment PIN_M1  -to SW[8]
set_location_assignment PIN_L2  -to SW[9]

# Green LEDs LEDG0..LEDG7 (PC)
set_location_assignment PIN_U22 -to LEDG[0]
set_location_assignment PIN_U21 -to LEDG[1]
set_location_assignment PIN_V22 -to LEDG[2]
set_location_assignment PIN_V21 -to LEDG[3]
set_location_assignment PIN_W22 -to LEDG[4]
set_location_assignment PIN_W21 -to LEDG[5]
set_location_assignment PIN_Y22 -to LEDG[6]
set_location_assignment PIN_Y21 -to LEDG[7]

# HEX0 (rightmost digit)
set_location_assignment PIN_J2  -to HEX0[0]
set_location_assignment PIN_J1  -to HEX0[1]
set_location_assignment PIN_H2  -to HEX0[2]
set_location_assignment PIN_H1  -to HEX0[3]
set_location_assignment PIN_F2  -to HEX0[4]
set_location_assignment PIN_F1  -to HEX0[5]
set_location_assignment PIN_E2  -to HEX0[6]

# HEX1
set_location_assignment PIN_E1  -to HEX1[0]
set_location_assignment PIN_H6  -to HEX1[1]
set_location_assignment PIN_H5  -to HEX1[2]
set_location_assignment PIN_H4  -to HEX1[3]
set_location_assignment PIN_G3  -to HEX1[4]
set_location_assignment PIN_D2  -to HEX1[5]
set_location_assignment PIN_D1  -to HEX1[6]

# HEX2
set_location_assignment PIN_G5  -to HEX2[0]
set_location_assignment PIN_G6  -to HEX2[1]
set_location_assignment PIN_C2  -to HEX2[2]
set_location_assignment PIN_C1  -to HEX2[3]
set_location_assignment PIN_E3  -to HEX2[4]
set_location_assignment PIN_E4  -to HEX2[5]
set_location_assignment PIN_D3  -to HEX2[6]

# HEX3 (leftmost digit)
set_location_assignment PIN_F4  -to HEX3[0]
set_location_assignment PIN_D5  -to HEX3[1]
set_location_assignment PIN_D6  -to HEX3[2]
set_location_assignment PIN_J4  -to HEX3[3]
set_location_assignment PIN_L8  -to HEX3[4]
set_location_assignment PIN_F3  -to HEX3[5]
set_location_assignment PIN_D4  -to HEX3[6]
