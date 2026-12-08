Library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ALUP is 
	port(
		IN1 : 	IN std_logic_vector(15 downto 0);
		IN2 : 	IN std_logic_vector(15 downto 0);
		ALUSel : IN std_logic;
		res : 	out std_logic_vector(15 downto 0);
		z : 		out std_logic
	);
	
end ALUP;

Architecture Logic of ALUP is

signal tempRes : std_logic_vector(15 downto 0);
begin
	with ALUSel select
		tempRes <= (std_logic_vector(signed(IN1) + (signed(IN2)))) when '0',
					  (std_logic_vector(signed(IN1) - (signed(IN2)))) when '1',
					  (others => '0')                            when others;
	
	res <= tempRes;
				 
	z <= '1' when tempres = x"0000" else '0';

end logic;
