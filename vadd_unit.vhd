library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

-- VADD: four 4-bit additions done at the same time (one per lane)
-- Lanes: [15:12] = V3, [11:8] = V2, [7:4] = V1, [3:0] = V0
entity vadd_unit is
port(
    A          : in  std_logic_vector(15 downto 0);  -- 4 packed 4-bit elements (from Rs)
    B          : in  std_logic_vector(15 downto 0);  -- 4 packed 4-bit elements (from Rt)
    VADDResult : out std_logic_vector(15 downto 0)
);
end vadd_unit;

architecture dataflow of vadd_unit is
begin
    -- Each sum is kept at 4 bits, so the carry out of a lane is dropped (wrap-around)
    VADDResult(15 downto 12) <= std_logic_vector(unsigned(A(15 downto 12)) + unsigned(B(15 downto 12))); -- lane 3
    VADDResult(11 downto 8)  <= std_logic_vector(unsigned(A(11 downto 8))  + unsigned(B(11 downto 8)));  -- lane 2
    VADDResult(7 downto 4)   <= std_logic_vector(unsigned(A(7 downto 4))   + unsigned(B(7 downto 4)));   -- lane 1
    VADDResult(3 downto 0)   <= std_logic_vector(unsigned(A(3 downto 0))   + unsigned(B(3 downto 0)));   -- lane 0
end dataflow;
