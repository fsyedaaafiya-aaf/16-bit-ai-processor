library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Member 1: 8 x 16-bit general-purpose register file.
-- All 8 registers (including R0) are writable in this proposed design.
-- Address-selection muxes (RegBSel) belong in the processor top level.
entity register_file is
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;
        we        : in  std_logic;
        ReadRegA  : in  std_logic_vector(2 downto 0);
        ReadRegB  : in  std_logic_vector(2 downto 0);
        WriteReg  : in  std_logic_vector(2 downto 0);
        DataWrite : in  std_logic_vector(15 downto 0);
        ReadDataA : out std_logic_vector(15 downto 0);
        ReadDataB : out std_logic_vector(15 downto 0)
    );
end entity;

architecture rtl of register_file is
    type reg_array_t is array (0 to 7) of std_logic_vector(15 downto 0);
    signal regs : reg_array_t := (others => (others => '0'));
begin
    process(clk, reset)
    begin
        if reset = '1' then
            regs <= (others => (others => '0'));
        elsif rising_edge(clk) then
            if we = '1' then
                regs(to_integer(unsigned(WriteReg))) <= DataWrite;
            end if;
        end if;
    end process;

    -- Two independent asynchronous read ports.
    ReadDataA <= regs(to_integer(unsigned(ReadRegA)));
    ReadDataB <= regs(to_integer(unsigned(ReadRegB)));
end architecture;
