library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Member 1: 512 x 16-bit Data RAM (9-bit direct address, 0..511).
-- Write: synchronous, on rising edge. Read: asynchronous.
-- Read is always available; LOAD use is controlled by writeback selection.
entity data_ram is
    port (
        clk       : in  std_logic;
        memWrite  : in  std_logic;
        Address   : in  std_logic_vector(8 downto 0);
        WriteData : in  std_logic_vector(15 downto 0);
        DataOut   : out std_logic_vector(15 downto 0)
    );
end entity;

architecture rtl of data_ram is
    type ram_t is array (0 to 511) of std_logic_vector(15 downto 0);
    signal ram : ram_t := (others => (others => '0'));
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if memWrite = '1' then
                ram(to_integer(unsigned(Address))) <= WriteData;
            end if;
        end if;
    end process;

    DataOut <= ram(to_integer(unsigned(Address)));
end architecture;
