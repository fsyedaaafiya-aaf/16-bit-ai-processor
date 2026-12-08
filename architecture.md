# Instruction set and memory architecture

Fixed 16-bit instructions, 4-bit opcodes, eight 16-bit registers (R0–R7), 8-bit PC, 256 × 16 instruction ROM and 512 × 16 data RAM. R0 is writable, not hardwired to zero.

| Format | [15:12] | Remaining fields |
|---|---|---|
| R-type | Opcode | Rd[11:9], Rs[8:6], Rt[5:3], unused[2:0] |
| ADDI | Opcode | Rd[11:9], Rs[8:6], signed immediate[5:0] |
| LOAD/STORE | Opcode | Rd[11:9], address[8:0] |
| BEQ | Opcode | first register[11:9], second register[8:6], absolute address[5:0] |
| JUMP | Opcode | absolute address[11:4], unused[3:0] |

| Opcode | Instruction | Function |
|---|---|---|
| 0000 | ADD | Scalar addition |
| 0001 | SUB | Scalar subtraction |
| 0010 | ADDI | Add sign-extended immediate |
| 0011 | LOAD | Read RAM |
| 0100 | STORE | Write RAM |
| 0101 | BEQ | Branch if registers equal |
| 0110 | JUMP | Absolute jump |
| 0111 | VADD | Four independent 4-bit additions, wrapping per lane |
| 1000 | DOT | Four signed 4-bit products, accumulated and sign-extended |
| 1001 | RELU | max(0, signed 16-bit operand) |

## Datapath

```mermaid
flowchart TD
    PC[Program counter] --> ROM[Instruction ROM]
    ROM --> CU[Control unit]
    ROM --> RF[Register file]
    RF --> ALU
    RF --> AI[VADD / DOT / ReLU]
    RF --> RAM[Data RAM]
    ALU --> WB[Writeback mux]
    AI --> WB
    RAM --> WB
    WB --> RF
    CU --> WB
    CU --> NEXT[Next PC selection]
    ALU --> NEXT
    NEXT --> PC
```

## Expected demonstration checkpoints

| PC | Operation | Expected output or state |
|---:|---|---|
| 0 | ADDI | R1 = 5 |
| 2 | ADD | R3 = 8 |
| 6 | STORE | RAM[300] = FFFB |
| 7 | LOAD | R7 = FFFB |
| 8 | BEQ | Next PC = 11 |
| 13 | JUMP | Next PC = 16 |
| 30 | VADD | 3333 hex |
| 38 | DOT | 256 |
| 40 | RELU | 246 |
| 45 | RELU | 0 |

These are expected checkpoints from the demonstration program, not newly measured results.
