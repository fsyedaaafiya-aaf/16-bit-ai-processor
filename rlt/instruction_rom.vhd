library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Member 1: 256 x 16-bit read-only instruction memory.
-- ROM contents are a small INSTRUCTION ENCODING DEMO, not the neuron program.
-- Replace constant program_rom contents with the team's final test program.
entity instruction_rom is
    port (
        ReadAddress : in  std_logic_vector(7 downto 0);
        Inst        : out std_logic_vector(15 downto 0)
    );
end entity;

architecture rtl of instruction_rom is
    type rom_t is array (0 to 255) of std_logic_vector(15 downto 0);
    constant program_rom : rom_t := (

    -- Scalar arithmetic and memory
     0 => "0010001000000101", -- ADDI R1, R0, 5      => 5
     1 => "0010010000000011", -- ADDI R2, R0, 3      => 3
     2 => "0000011001010000", -- ADD  R3, R1, R2     => 8
     3 => "0001100001010000", -- SUB  R4, R1, R2     => 2
     4 => "0001101010001000", -- SUB  R5, R2, R1     => -2
     5 => "0010110101111101", -- ADDI R6, R5, -3     => -5
     6 => "0100110100101100", -- STORE R6, 300
     7 => "0011111100101100", -- LOAD  R7, 300       => -5

    -- Taken branch: R7 equals R6, so skip addresses 9 and 10
     8 => "0101111110001011", -- BEQ R7, R6, 11
     9 => "0010111000011110", -- Skipped: ADDI R7, R0, 30
    10 => "0110000010100000", -- Skipped: J 10

    -- Untaken branch: R1 differs from R2, so execute address 12
    11 => "0101001010001110", -- BEQ R1, R2, 14
    12 => "0010100000001001", -- ADDI R4, R0, 9      => 9

    -- Jump skips addresses 14 and 15
    13 => "0110000100000000", -- J 16
    14 => "0010100000011110", -- Skipped: ADDI R4, R0, 30
    15 => "0110000011110000", -- Skipped: J 15

    -- ReLU: negative, positive, and zero
    16 => "1001011101000000", -- RELU R3, R5         => 0
    17 => "1001100001000000", -- RELU R4, R1         => 5
    18 => "1001110000000000", -- RELU R6, R0         => 0

    -- Build packed vector 0x1111 using legal scalar instructions.
    -- Start with 17, double eight times, then add 17.
    19 => "0010001000010001", -- ADDI R1, R0, 17     => 0x0011
    20 => "0000001001001000", -- ADD R1, R1, R1      => 0x0022
    21 => "0000001001001000", -- ADD R1, R1, R1      => 0x0044
    22 => "0000001001001000", -- ADD R1, R1, R1      => 0x0088
    23 => "0000001001001000", -- ADD R1, R1, R1      => 0x0110
    24 => "0000001001001000", -- ADD R1, R1, R1      => 0x0220
    25 => "0000001001001000", -- ADD R1, R1, R1      => 0x0440
    26 => "0000001001001000", -- ADD R1, R1, R1      => 0x0880
    27 => "0000001001001000", -- ADD R1, R1, R1      => 0x1100
    28 => "0010001001010001", -- ADDI R1, R1, 17     => 0x1111

    -- Positive packed-vector arithmetic
    29 => "0000010001001000", -- ADD  R2, R1, R1     => 0x2222
    30 => "0111011001010000", -- VADD R3, R1, R2     => 0x3333
    31 => "1000100001010000", -- DOT  R4, R1, R2     => 8

    -- Signed packed-vector arithmetic
    32 => "0010101000111111", -- ADDI R5, R0, -1     => 0xFFFF
    33 => "1000110001101000", -- DOT  R6, R1, R5     => -4
    34 => "0111111001101000", -- VADD R7, R1, R5     => 0x0000

    -- VADD overflow and maximum positive signed DOT
    35 => "0000010010010000", -- ADD R2, R2, R2      => 0x4444
    36 => "0000010010010000", -- ADD R2, R2, R2      => 0x8888
    37 => "0111011010010000", -- VADD R3, R2, R2     => 0x0000
    38 => "1000100010010000", -- DOT  R4, R2, R2     => 256

    -- Neuron calculation: ReLU(DOT - 10), positive result
    39 => "0010100100110110", -- ADDI R4, R4, -10    => 246
    40 => "1001110100000000", -- RELU R6, R4         => 246
    41 => "0100110100101101", -- STORE R6, 301
    42 => "0011111100101101", -- LOAD  R7, 301       => 246

    -- Neuron calculation: ReLU(DOT - 10), negative input
    43 => "1000100001101000", -- DOT  R4, R1, R5     => -4
    44 => "0010100100110110", -- ADDI R4, R4, -10    => -14
    45 => "1001110100000000", -- RELU R6, R4         => 0
    46 => "0100110100101110", -- STORE R6, 302
    47 => "0011111100101110", -- LOAD  R7, 302       => 0

    -- Stay here after completing the program
    48 => "0110001100000000", -- J 48

    others => (others => '0')
	 );
begin
    -- Asynchronous ROM read; index is the 8-bit PC.
    Inst <= program_rom(to_integer(unsigned(ReadAddress)));
end architecture;
