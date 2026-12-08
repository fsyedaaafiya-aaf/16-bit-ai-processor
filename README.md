# Custom 16-bit AI Processor

A collaborative Computer Engineering project at Abu Dhabi University (2026), implementing a fixed-width Harvard architecture processor in VHDL with dedicated vector arithmetic and neural-network-oriented operations.

## Overview

The processor supports seven conventional instructions and three AI instructions (VADD, DOT and ReLU). Instruction ROM and data RAM are separate, and AI operations are integrated into the main datapath.

| Specification | Value |
|---|---|
| Instruction and data width | 16 bits |
| Register file | 8 registers, 2 read ports, 1 write port |
| Instruction ROM | 256 × 16 bits |
| Data RAM | 512 × 16 bits |
| Program counter | 8 bits |
| FPGA target | Cyclone II EP2C20F484C7 (Terasic DE1) |
| Tools | ModelSim, Quartus II 13.0 SP1 |

See [instruction formats, opcodes and datapath](docs/architecture.md) for more detail.

## My contributions — Syeda Aafiya Fathima

- Defined instruction formats and opcode assignments for ten instructions.
- Documented register and memory organization and address widths.
- Implemented `instruction_rom.vhd`, `register_file.vhd` and `data_ram.vhd`.
- Prepared the encoded ROM demonstration program and expected checkpoints.
- Participated in integrated verification with the team.

The control unit, ALU and AI arithmetic modules were separate team responsibilities. The full processor and FPGA integration are collaborative work.

## Repository structure

- `rtl/` — nine original processor VHDL modules
- `testbenches/` — four original assertion-based testbenches
- `fpga/` — board wrapper, display decoder and Quartus project configuration
- `simulation/` — ModelSim compile/run script
- `docs/` — ISA documentation and original synthesis, fitter and timing summaries

## Simulation

Open ModelSim, change the working directory to the repository root, and run:

```tcl
do simulation/run.do
```

The testbenches cover vector addition, signed dot products, ReLU and integrated processor execution, including memory access, branches and jumps. The script was prepared for this repository and has not been executed in the packaging environment.

## FPGA demonstration

Open `fpga/AI_Processor_FPGA.qpf` using a Quartus version supporting Cyclone II. Compile the project and use Quartus Programmer with the generated SOF file and the matching DE1 board.

- KEY0: reset
- KEY1: manual instruction step
- SW9: automatic stepping
- SW1:0: result (00), PC (01), instruction count (10)
- Green LEDs: program counter

The original team project was successfully demonstrated on Cyclone II hardware. The archived fitter report records 11,233 of 18,752 logic elements (60%). The timing report contains negative slack; successful functional demonstration is not evidence of full timing closure. No new synthesis or hardware verification was performed for this repository package.

## Limitations

The ROM contains a fixed demonstration program; ADDI has a signed six-bit immediate and BEQ a six-bit absolute target. Verification is functional rather than exhaustive.

## Credits and publication

Academic team project, CEN-468 Computer Organization and Design. AI assistance was used during development and documentation as declared in the individual report. Shared code should be published only with the permission of all relevant contributors. No open-source license is assigned here.
