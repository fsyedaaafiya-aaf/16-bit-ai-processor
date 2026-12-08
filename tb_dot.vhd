library IEEE;
use IEEE.std_logic_1164.all;

entity tb_dot is
end tb_dot;

architecture Behavioral of tb_dot is

    component dot_unit
        port(
            A         : in  std_logic_vector(15 downto 0);
            B         : in  std_logic_vector(15 downto 0);
            DOTResult : out std_logic_vector(15 downto 0)
        );
    end component;

    signal A         : std_logic_vector(15 downto 0) := (others => '0');
    signal B         : std_logic_vector(15 downto 0) := (others => '0');
    signal DOTResult : std_logic_vector(15 downto 0);

begin

    DUT: dot_unit
        port map (A => A, B => B, DOTResult => DOTResult);

    process
    begin

        -- TC1: neuron demo, W . X
        -- 2*3 + (-3)*2 + 1*(-1) + 4*1 = 3
        A <= x"2D14"; B <= x"32F1";
        wait for 10 ns;
        assert DOTResult = x"0003" report "TC1 demo failed" severity error;

        -- TC2: positive values
        -- 1*1 + 1*2 + 1*3 + 1*4 = 10
        A <= x"1111"; B <= x"1234";
        wait for 10 ns;
        assert DOTResult = x"000A" report "TC2 positive failed" severity error;

        -- TC3: negative result
        -- 1*(-1) four times = -4
        A <= x"1111"; B <= x"FFFF";
        wait for 10 ns;
        assert DOTResult = x"FFFC" report "TC3 negative failed" severity error;

        -- TC4: zero operand
        A <= x"0000"; B <= x"7777";
        wait for 10 ns;
        assert DOTResult = x"0000" report "TC4 zero failed" severity error;

        -- TC5: 9-bit first-stage sum
        -- (-8)*(-8) + (-8)*(-8) = 128, needs 9 bits (SumHigh), other lanes 0
        A <= x"8800"; B <= x"8800";
        wait for 10 ns;
        assert DOTResult = x"0080" report "TC5 9-bit intermediate failed" severity error;

        -- TC6: largest result, needs all 10 bits
        -- (-8)*(-8) four times = 256
        A <= x"8888"; B <= x"8888";
        wait for 10 ns;
        assert DOTResult = x"0100" report "TC6 maximum failed" severity error;

        -- TC7: most negative result, checks sign extension
        -- 7*(-8) four times = -224 = FF20
        A <= x"7777"; B <= x"8888";
        wait for 10 ns;
        assert DOTResult = x"FF20" report "TC7 minimum / sign extension failed" severity error;

        -- TC8: maximum positive elements
        -- 7*7 four times = 196
        A <= x"7777"; B <= x"7777";
        wait for 10 ns;
        assert DOTResult = x"00C4" report "TC8 max positive failed" severity error;

        report "tb_dot completed.";
        wait;

    end process;

end Behavioral;
