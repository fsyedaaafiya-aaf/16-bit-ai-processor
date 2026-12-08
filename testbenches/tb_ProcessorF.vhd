library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_ProcessorF is
end tb_ProcessorF;

architecture Simulation of tb_ProcessorF is

    component ProcessorF is
        port (
            clk, reset : in  std_logic;
            pcOut      : out std_logic_vector(7 downto 0);
            Result     : out std_logic_vector(15 downto 0)
        );
    end component;

    constant ClockPeriod : time := 20 ns;

    signal clk      : std_logic := '0';
    signal reset    : std_logic := '1';
    signal pcOut    : std_logic_vector(7 downto 0);
    signal Result   : std_logic_vector(15 downto 0);
    signal finished : boolean := false;

begin

    DUT : ProcessorF
        port map (
            clk    => clk,
            reset  => reset,
            pcOut  => pcOut,
            Result => Result
        );

    ClockGeneration : process
    begin
        while not finished loop
            clk <= '0';
            wait for ClockPeriod / 2;

            clk <= '1';
            wait for ClockPeriod / 2;
        end loop;

        clk <= '0';
        wait;
    end process;

    Testing : process

        procedure CheckInstruction (
            ExpectedPC     : natural;
            ExpectedResult : integer;
            CheckResult    : boolean := true
        ) is
        begin
            -- Check after combinational logic settles,
            -- before the instruction's ending rising edge.
            wait for ClockPeriod / 4;

            assert pcOut =
                   std_logic_vector(to_unsigned(ExpectedPC, 8))
                report "Incorrect PC. Expected address " &
                       integer'image(ExpectedPC)
                severity failure;

            if CheckResult then
                assert Result =
                       std_logic_vector(to_signed(ExpectedResult, 16))
                    report "Incorrect result at address " &
                           integer'image(ExpectedPC) &
                           ". Expected " &
                           integer'image(ExpectedResult)
                    severity failure;
            end if;

            -- Allow the instruction to commit its result.
            wait until rising_edge(clk);
            wait for 1 ns;
        end procedure;

    begin

        -- Reset the processor.
        reset <= '1';
        wait for 2 * ClockPeriod;

        assert pcOut = x"00"
            report "Reset failed: PC is not zero."
            severity failure;

        wait until falling_edge(clk);
        reset <= '0';
        wait for 1 ns;

        -- Scalar arithmetic
        CheckInstruction(0, 5);       -- ADDI R1, R0, 5
        CheckInstruction(1, 3);       -- ADDI R2, R0, 3
        CheckInstruction(2, 8);       -- ADD R3, R1, R2
        CheckInstruction(3, 2);       -- SUB R4, R1, R2
        CheckInstruction(4, -2);      -- SUB R5, R2, R1
        CheckInstruction(5, -5);      -- ADDI R6, R5, -3

        -- Store and load a negative value.
        CheckInstruction(6, 0, false); -- STORE R6, 300
        CheckInstruction(7, -5);       -- LOAD R7, 300

        -- Taken BEQ must skip addresses 9 and 10.
        CheckInstruction(8, 0, false);
        CheckInstruction(11, 0, false);

        -- Untaken BEQ at 11 must continue to address 12.
        CheckInstruction(12, 9);

        -- Jump at 13 must skip addresses 14 and 15.
        CheckInstruction(13, 0, false);

        -- ReLU: negative, positive, and zero
        CheckInstruction(16, 0);
        CheckInstruction(17, 5);
        CheckInstruction(18, 0);

        -- Build R1 = 0x1111.
        CheckInstruction(19, 17);
        CheckInstruction(20, 34);
        CheckInstruction(21, 68);
        CheckInstruction(22, 136);
        CheckInstruction(23, 272);
        CheckInstruction(24, 544);
        CheckInstruction(25, 1088);
        CheckInstruction(26, 2176);
        CheckInstruction(27, 4352);
        CheckInstruction(28, 4369);    -- 0x1111

        -- Positive vector arithmetic
        CheckInstruction(29, 8738);    -- R2 = 0x2222
        CheckInstruction(30, 13107);   -- VADD = 0x3333
        CheckInstruction(31, 8);       -- DOT = 8

        -- Negative packed-vector elements
        CheckInstruction(32, -1);      -- R5 = 0xFFFF
        CheckInstruction(33, -4);      -- DOT = -4
        CheckInstruction(34, 0);       -- VADD = 0x0000

        -- Lane overflow and DOT accumulator width
        CheckInstruction(35, 17476);   -- R2 = 0x4444
        CheckInstruction(36, -30584);  -- R2 = 0x8888
        CheckInstruction(37, 0);       -- VADD wraps each lane
        CheckInstruction(38, 256);     -- DOT of four (-8)*(-8)

        -- Positive neuron result: ReLU(256 - 10)
        CheckInstruction(39, 246);
        CheckInstruction(40, 246);
        CheckInstruction(41, 0, false); -- STORE R6, 301
        CheckInstruction(42, 246);      -- LOAD R7, 301

        -- Negative neuron input: ReLU(-4 - 10)
        CheckInstruction(43, -4);
        CheckInstruction(44, -14);
        CheckInstruction(45, 0);
        CheckInstruction(46, 0, false); -- STORE R6, 302
        CheckInstruction(47, 0);        -- LOAD R7, 302

        -- Final jump must remain at address 48.
        CheckInstruction(48, 0, false);
        CheckInstruction(48, 0, false);

        assert pcOut = x"30"
            report "Final self-loop failed: expected PC = 48."
            severity failure;

        report "PASS: all ten instructions, both BEQ outcomes, and AI calculations passed."
            severity note;

        finished <= true;
        wait;

    end process;

end Simulation;
