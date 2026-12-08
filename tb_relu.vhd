library IEEE;
use IEEE.std_logic_1164.all;

entity tb_relu is
end tb_relu;

architecture Behavioral of tb_relu is

    component relu_unit
        port(
            Rs         : in  std_logic_vector(15 downto 0);
            RELUResult : out std_logic_vector(15 downto 0)
        );
    end component;

    signal Rs         : std_logic_vector(15 downto 0) := (others => '0');
    signal RELUResult : std_logic_vector(15 downto 0);

begin

    DUT: relu_unit
        port map (Rs => Rs, RELUResult => RELUResult);

    process
    begin

        -- TC1: small positive (neuron demo, W.X + b = 4)
        -- Rs(15) = 0, so the output keeps Rs
        Rs <= x"0004";
        wait for 10 ns;
        assert RELUResult = x"0004" report "TC1 positive failed" severity error;

        -- TC2: zero
        -- Rs(15) = 0, so 0 stays 0
        Rs <= x"0000";
        wait for 10 ns;
        assert RELUResult = x"0000" report "TC2 zero failed" severity error;

        -- TC3: -1
        -- Rs(15) = 1, so the output becomes 0
        Rs <= x"FFFF";
        wait for 10 ns;
        assert RELUResult = x"0000" report "TC3 minus one failed" severity error;

        -- TC4: -2 (SUB R5, R3, R4 in the processor test)
        -- Rs(15) = 1, so the output becomes 0
        Rs <= x"FFFE";
        wait for 10 ns;
        assert RELUResult = x"0000" report "TC4 minus two failed" severity error;

        -- TC5: largest positive, +32767
        -- Rs(15) = 0, so the output keeps Rs
        Rs <= x"7FFF";
        wait for 10 ns;
        assert RELUResult = x"7FFF" report "TC5 max positive failed" severity error;

        -- TC6: most negative, -32768
        -- only bit 15 is 1, and that is enough to give 0
        Rs <= x"8000";
        wait for 10 ns;
        assert RELUResult = x"0000" report "TC6 min negative failed" severity error;

        report "tb_relu completed.";
        wait;

    end process;

end Behavioral;
