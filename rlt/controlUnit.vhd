library IEEE;
use IEEE.std_logic_1164.all;

entity ControlUnit is
    port (
        opcode       : in  std_logic_vector(3 downto 0);
        we           : out std_logic;
        ALUConst     : out std_logic;
        ALUSel       : out std_logic;
        jumpSelect   : out std_logic;
        RegBSel      : out std_logic;
        BEQSignal    : out std_logic;
        memWrite     : out std_logic;
        DataWriteSel : out std_logic_vector(2 downto 0)
    );
end ControlUnit;

architecture ControlLogic of ControlUnit is
begin

    process(opcode)
    begin
        we           <= '0';
        ALUConst     <= '0';
        ALUSel       <= '0';
        jumpSelect   <= '0';
        RegBSel      <= '0';
        BEQSignal    <= '0';
        memWrite     <= '0';
        DataWriteSel <= "000";

        case opcode is

            when "0000" =>              -- ADD
                we <= '1';

            when "0001" =>              -- SUB
                we     <= '1';
                ALUSel <= '1';

            when "0010" =>              -- ADDI
                we       <= '1';
                ALUConst <= '1';

            when "0011" =>              -- LOAD
                we           <= '1';
                DataWriteSel <= "010";

            when "0100" =>              -- STORE
                RegBSel  <= '1';
                memWrite <= '1';

            when "0101" =>              -- BEQ
                RegBSel   <= '1';
                ALUSel    <= '1';
                BEQSignal <= '1';

            when "0110" =>              -- JUMP
                jumpSelect <= '1';

            when "0111" =>              -- VADD
                we           <= '1';
                DataWriteSel <= "011";

            when "1000" =>              -- DOT
                we           <= '1';
                DataWriteSel <= "100";

            when "1001" =>              -- RELU
                we           <= '1';
                DataWriteSel <= "001";

            when others =>
                null;                 

        end case;
    end process;

end ControlLogic;
