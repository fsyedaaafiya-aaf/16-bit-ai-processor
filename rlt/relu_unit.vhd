library IEEE;
use IEEE.std_logic_1164.all;

-- RELU: a 2-input mux, the select line is the sign bit Rs[15]
entity relu_unit is
port(
    Rs         : in  std_logic_vector(15 downto 0);  -- ReadDataA
    RELUResult : out std_logic_vector(15 downto 0)
);
end relu_unit;

architecture dataflow of relu_unit is
begin
    with Rs(15) select
        RELUResult <= Rs              when '0',      -- positive or zero: keep Rs
                      (others => '0') when others;   -- negative: 16-bit zero
end dataflow;
