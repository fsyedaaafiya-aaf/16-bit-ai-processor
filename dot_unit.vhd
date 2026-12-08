library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

-- DOT: multiply the 4 signed lanes of A and B, then add the 4 products
-- Lanes: [15:12] = V3, [11:8] = V2, [7:4] = V1, [3:0] = V0
entity dot_unit is
port(
    A         : in  std_logic_vector(15 downto 0);  -- 4 signed 4-bit elements (from Rs)
    B         : in  std_logic_vector(15 downto 0);  -- 4 signed 4-bit elements (from Rt)
    DOTResult : out std_logic_vector(15 downto 0)
);
end dot_unit;

architecture dataflow of dot_unit is
    signal P3, P2, P1, P0  : signed(7 downto 0);  -- products: 4 bits x 4 bits = 8 bits
    signal SumHigh, SumLow : signed(8 downto 0);  -- first-stage sums: 9 bits
    signal SumTotal        : signed(9 downto 0);  -- final sum: 10 bits
begin
    -- Stage 1: four signed 4 x 4 multipliers
    P3 <= signed(A(15 downto 12)) * signed(B(15 downto 12));
    P2 <= signed(A(11 downto 8))  * signed(B(11 downto 8));
    P1 <= signed(A(7 downto 4))   * signed(B(7 downto 4));
    P0 <= signed(A(3 downto 0))   * signed(B(3 downto 0));

    -- Stage 2: two first-stage additions (9-bit results)
    SumHigh <= resize(P3, 9) + resize(P2, 9);
    SumLow  <= resize(P1, 9) + resize(P0, 9);

    -- Stage 3: one final addition (10-bit result)
    SumTotal <= resize(SumHigh, 10) + resize(SumLow, 10);

    -- Sign extension from 10 bits to 16 bits
    DOTResult <= std_logic_vector(resize(SumTotal, 16));
end dataflow;
