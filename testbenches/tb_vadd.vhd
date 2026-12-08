library IEEE;
use IEEE.std_logic_1164.all;

entity tb_vadd is
end tb_vadd;

architecture Behavioral of tb_vadd is

    component vadd_unit
        port(
            A          : in  std_logic_vector(15 downto 0);
            B          : in  std_logic_vector(15 downto 0);
            VADDResult : out std_logic_vector(15 downto 0)
        );
    end component;

    signal A          : std_logic_vector(15 downto 0) := (others => '0');
    signal B          : std_logic_vector(15 downto 0) := (others => '0');
    signal VADDResult : std_logic_vector(15 downto 0);

begin

    DUT: vadd_unit
        port map (A => A, B => B, VADDResult => VADDResult);

    process
    begin

        -- TC1: positive values
        -- (1, 2, 3, 4) + (1, 1, 1, 1) = (2, 3, 4, 5)
        A <= x"1234"; B <= x"1111";
        wait for 10 ns;
        assert VADDResult = x"2345" report "TC1 positive failed" severity error;

        -- TC2: negative values
        -- (-1, -2, -3, -4) + (-1, -1, -1, -1) = (-2, -3, -4, -5)
        A <= x"FEDC"; B <= x"FFFF";
        wait for 10 ns;
        assert VADDResult = x"EDCB" report "TC2 negative failed" severity error;

        -- TC3: zero operand
        -- (2, -3, 1, 4) + 0 = (2, -3, 1, 4)
        A <= x"2D14"; B <= x"0000";
        wait for 10 ns;
        assert VADDResult = x"2D14" report "TC3 zero failed" severity error;

        -- TC4: maximum + minimum
        -- 7 + (-8) = -1 in every lane
        A <= x"7777"; B <= x"8888";
        wait for 10 ns;
        assert VADDResult = x"FFFF" report "TC4 max + min failed" severity error;

        -- TC5: overflow, positive side
        -- 7 + 1 = 8 does not fit, wraps to -8 (1000) in every lane
        A <= x"7777"; B <= x"1111";
        wait for 10 ns;
        assert VADDResult = x"8888" report "TC5 positive overflow failed" severity error;

        -- TC6: overflow, negative side
        -- (-8) + (-1) = -9 does not fit, wraps to 7 (0111) in every lane
        A <= x"8888"; B <= x"FFFF";
        wait for 10 ns;
        assert VADDResult = x"7777" report "TC6 negative overflow failed" severity error;

        -- TC7: mixed lanes (neuron demo values X and W)
        -- (2, -3, 1, 4) + (3, 2, -1, 1) = (5, -1, 0, 5)
        A <= x"2D14"; B <= x"32F1";
        wait for 10 ns;
        assert VADDResult = x"5F05" report "TC7 mixed lanes failed" severity error;

        report "tb_vadd completed.";
        wait;

    end process;

end Behavioral;
