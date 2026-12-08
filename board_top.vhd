library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

-- FPGA bonus: board wrapper around ProcessorF (DE1 / Cyclone II)
--
--   LEDG[7:0]  : current PC
--   HEX3..HEX0 : 16 bits in hex, chosen by SW1:0
--                  00 = Result   (value the instruction at the PC is about to write)
--                  01 = PC       (shown as 00xx)
--                  10 = number of instructions executed since reset
--                  11 = Result
--   KEY0       : reset (press = reset)
--   KEY1       : execute ONE instruction (when SW9 = 0)
--   SW9        : 0 = manual stepping with KEY1, 1 = automatic (about 2 instructions/second)
--
-- ProcessorF is single-cycle, so one clock pulse = one instruction.
-- Result is shown BEFORE the pulse commits it, the same way tb_ProcessorF checks it.
entity board_top is
generic(
    DEBOUNCE_CYCLES : positive := 1_000_000;   -- 20 ms at 50 MHz
    SLOW_CYCLES     : positive := 25_000_000   -- 0.5 s at 50 MHz
);
port(
    CLOCK_50 : in  std_logic;
    KEY      : in  std_logic_vector(3 downto 0);   -- active low buttons
    SW       : in  std_logic_vector(9 downto 0);
    HEX0     : out std_logic_vector(6 downto 0);
    HEX1     : out std_logic_vector(6 downto 0);
    HEX2     : out std_logic_vector(6 downto 0);
    HEX3     : out std_logic_vector(6 downto 0);
    LEDG     : out std_logic_vector(7 downto 0)
);
end board_top;

architecture Structural of board_top is

    component ProcessorF is
        port (
            clk, reset : in  std_logic;
            pcOut      : out std_logic_vector(7 downto 0);
            Result     : out std_logic_vector(15 downto 0)
        );
    end component;

    component hex7seg is
        port (
            digit : in  std_logic_vector(3 downto 0);
            seg   : out std_logic_vector(6 downto 0)
        );
    end component;

    -- reset and switch synchronizers
    signal rstSync  : std_logic_vector(1 downto 0) := "11";
    signal autoSync : std_logic_vector(1 downto 0) := "00";
    signal reset    : std_logic;
    signal autoMode : std_logic;

    -- KEY1 debounce
    signal keySync   : std_logic_vector(1 downto 0) := "11";
    signal keyStable : std_logic := '1';
    signal keyPrev   : std_logic := '1';
    signal keyPulse  : std_logic := '0';
    signal dbCount   : integer range 0 to DEBOUNCE_CYCLES := 0;

    -- slow automatic tick
    signal slowCount : integer range 0 to SLOW_CYCLES - 1 := 0;
    signal slowTick  : std_logic := '0';

    -- one instruction per stepEvent
    signal stepEvent : std_logic;
    signal procClk   : std_logic := '0';
    signal stepCount : unsigned(15 downto 0) := (others => '0');

    -- processor and display
    signal pc      : std_logic_vector(7 downto 0);
    signal Result  : std_logic_vector(15 downto 0);
    signal shown   : std_logic_vector(15 downto 0);

begin

    ------------------------------------------------------------------
    -- Synchronize reset (KEY0) and SW9 to the 50 MHz clock
    ------------------------------------------------------------------
    process(CLOCK_50)
    begin
        if rising_edge(CLOCK_50) then
            rstSync  <= rstSync(0)  & (not KEY(0));
            autoSync <= autoSync(0) & SW(9);
        end if;
    end process;

    reset    <= rstSync(1);
    autoMode <= autoSync(1);

    ------------------------------------------------------------------
    -- KEY1: debounce, then one pulse per press
    ------------------------------------------------------------------
    process(CLOCK_50)
    begin
        if rising_edge(CLOCK_50) then
            keySync <= keySync(0) & KEY(1);

            if keySync(1) = keyStable then
                dbCount <= 0;
            elsif dbCount = DEBOUNCE_CYCLES then
                keyStable <= keySync(1);
                dbCount   <= 0;
            else
                dbCount <= dbCount + 1;
            end if;

            keyPrev  <= keyStable;
            keyPulse <= keyPrev and (not keyStable);   -- falling edge = button pressed
        end if;
    end process;

    ------------------------------------------------------------------
    -- Slow tick for automatic mode
    ------------------------------------------------------------------
    process(CLOCK_50)
    begin
        if rising_edge(CLOCK_50) then
            if slowCount = SLOW_CYCLES - 1 then
                slowCount <= 0;
                slowTick  <= '1';
            else
                slowCount <= slowCount + 1;
                slowTick  <= '0';
            end if;
        end if;
    end process;

    ------------------------------------------------------------------
    -- Step event -> processor clock pulse, and instruction counter
    ------------------------------------------------------------------
    stepEvent <= slowTick when autoMode = '1' else keyPulse;

    process(CLOCK_50)
    begin
        if rising_edge(CLOCK_50) then
            procClk <= stepEvent;   -- registered, glitch-free clock pulse for ProcessorF

            if reset = '1' then
                stepCount <= (others => '0');
            elsif stepEvent = '1' then
                stepCount <= stepCount + 1;
            end if;
        end if;
    end process;

    ------------------------------------------------------------------
    -- The processor
    ------------------------------------------------------------------
    CPU : ProcessorF
        port map (
            clk    => procClk,
            reset  => reset,
            pcOut  => pc,
            Result => Result
        );

    ------------------------------------------------------------------
    -- Display
    ------------------------------------------------------------------
    with SW(1 downto 0) select
        shown <= Result                    when "00",
                 x"00" & pc                when "01",
                 std_logic_vector(stepCount) when "10",
                 Result                    when others;

    LEDG <= pc;

    D0 : hex7seg port map (digit => shown(3 downto 0),   seg => HEX0);
    D1 : hex7seg port map (digit => shown(7 downto 4),   seg => HEX1);
    D2 : hex7seg port map (digit => shown(11 downto 8),  seg => HEX2);
    D3 : hex7seg port map (digit => shown(15 downto 12), seg => HEX3);

end Structural;
