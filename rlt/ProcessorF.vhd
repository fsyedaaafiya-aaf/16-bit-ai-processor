library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ProcessorF is
    port (
        clk, reset : in  std_logic;
        pcOut      : out std_logic_vector(7 downto 0);
        Result     : out std_logic_vector(15 downto 0)
    );
end ProcessorF;

architecture Integrate of ProcessorF is

    -- Instruction ROM
    component instruction_rom is
        port (
            ReadAddress : in  std_logic_vector(7 downto 0);
            Inst        : out std_logic_vector(15 downto 0)
        );
    end component;

    -- Control Unit
    component ControlUnit is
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
    end component;

    -- Register File
    component register_file is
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
    end component;
	 
	 --ALU Component
	 component ALUP is
		port(
			IN1 		: 	IN std_logic_vector(15 downto 0);
			IN2 		: 	IN std_logic_vector(15 downto 0);
			ALUSel 	: 	IN std_logic;
			res	   : 	out std_logic_vector(15 downto 0);
			z 			: 	out std_logic
		);
	end component;
	
	--RAM Component
	component data_ram is
    port (
        clk       : in  std_logic;
        memWrite  : in  std_logic;
        Address   : in  std_logic_vector(8 downto 0);
        WriteData : in  std_logic_vector(15 downto 0);
        DataOut   : out std_logic_vector(15 downto 0)
    );
	end component;
	
	--Relu Component
	component relu_unit is
    port (
        Rs         : in  std_logic_vector(15 downto 0);
        RELUresult : out std_logic_vector(15 downto 0)
    );
	end component;

	--Vadd Component
	component vadd_unit is
		 port (
			  A          : in  std_logic_vector(15 downto 0);
			  B          : in  std_logic_vector(15 downto 0);
			  VADDResult : out std_logic_vector(15 downto 0)
		 );
	end component;

	--Dot Component
	component dot_unit is
		 port (
			  A         : in  std_logic_vector(15 downto 0);
			  B         : in  std_logic_vector(15 downto 0);
			  DOTResult : out std_logic_vector(15 downto 0)
		 );
	end component;

    -- PC signals
    signal PC          : std_logic_vector(7 downto 0);
    signal NextPC      : std_logic_vector(7 downto 0);
    signal PCPlus1     : std_logic_vector(7 downto 0);
    signal AfterBranch : std_logic_vector(7 downto 0);
    signal BranchTaken : std_logic;
    signal Z           : std_logic;

    -- Instruction and its fields (slicing values stored in signals)
    signal Inst        : std_logic_vector(15 downto 0);
    signal opcode      : std_logic_vector(3 downto 0);

    signal RdAddr      : std_logic_vector(2 downto 0);
    signal RsAddr      : std_logic_vector(2 downto 0);
    signal RtAddr      : std_logic_vector(2 downto 0);

    signal Immediate6  : std_logic_vector(5 downto 0);
    signal RAMAddress  : std_logic_vector(8 downto 0);
    signal BEQAddress  : std_logic_vector(5 downto 0);
    signal JumpAddress : std_logic_vector(7 downto 0);

    -- Control signals
    signal we           : std_logic;
    signal ALUConst     : std_logic;
    signal ALUSel       : std_logic;
    signal jumpSelect   : std_logic;
    signal RegBSel      : std_logic;
    signal BEQSignal    : std_logic;
    signal memWrite     : std_logic;
    signal DataWriteSel : std_logic_vector(2 downto 0);

    -- Register File signals
    signal ReadRegB  : std_logic_vector(2 downto 0);
    signal DataWrite : std_logic_vector(15 downto 0);
    signal ReadDataA : std_logic_vector(15 downto 0);
    signal ReadDataB : std_logic_vector(15 downto 0);
	 
	 --DataWriteSel inputs signals 
	 signal ALUres 	: std_logic_vector(15 downto 0); 
	 signal ReluRes 	: std_logic_vector(15 downto 0);
	 signal RAMres		: std_logic_vector(15 downto 0);
	 signal VADDres	: std_logic_vector(15 downto 0);
	 signal DOTres		: std_logic_vector(15 downto 0);
	 
	 --ALU signals
	 signal ALUinputB 		: std_logic_vector(15 downto 0);
	 signal extendedConst  : std_logic_vector(15 downto 0);
	 
	 signal RAMWriteEnable : std_logic;

begin
    -- PC register
    process(clk, reset)
    begin
        if reset = '1' then
            PC <= (others => '0');
        elsif rising_edge(clk) then
            PC <= NextPC;
        end if;
    end process;
	 
	 Result <= DataWrite;

    -- Current instruction address
    pcOut <= PC;

    PCPlus1 <= std_logic_vector(unsigned(PC) + 1);

    -- Branch condition
    BranchTaken <= BEQSignal and Z;

    -- MUX 1: PC+1 address or absolute BEQ target
    with BranchTaken select
        AfterBranch <= PCPlus1           when '0',
                       ("00" & BEQAddress) when '1',
                       PCPlus1           when others;

    -- MUX 2: mux 1 ans or Jump target
    with jumpSelect select
        NextPC <= AfterBranch when '0',
                  JumpAddress when '1',
                  AfterBranch when others;

    -- Instruction ROM connection
    ROM_inst : instruction_rom port map (
            ReadAddress => PC,
            Inst        => Inst
        );

    -- Instruction field slicing
    opcode <= Inst(15 downto 12);

    RdAddr <= Inst(11 downto 9);
    RsAddr <= Inst(8 downto 6);
    RtAddr <= Inst(5 downto 3);

    Immediate6  <= Inst(5 downto 0);
    RAMAddress  <= Inst(8 downto 0);
    BEQAddress  <= Inst(5 downto 0);
    JumpAddress <= Inst(11 downto 4);

    -- Control Unit connection
    Control_Signals : ControlUnit port map (
            opcode       => opcode,
            we           => we,
            ALUConst     => ALUConst,
            ALUSel       => ALUSel,
            jumpSelect   => jumpSelect,
            RegBSel      => RegBSel,
            BEQSignal    => BEQSignal,
            memWrite     => memWrite,
            DataWriteSel => DataWriteSel
        );

    -- Register File connection
    Registers : register_file port map (
            clk       => clk,
            reset     => reset,
            we        => we,
            ReadRegA  => RsAddr,
            ReadRegB  => ReadRegB,
            WriteReg  => RdAddr,
            DataWrite => DataWrite,
            ReadDataA => ReadDataA,
            ReadDataB => ReadDataB
        );
		  
	 -- selecting if RegB is rt or rd (cuz in store/branch, its in place of rd)
	 with regBSel select
			ReadRegB <= RtAddr when '0',
							RdAddr when '1',
							RdAddr when others;
							
	 with dataWriteSel select 
			DataWrite <= ALUres  when "000",
							 ReluRes when "001",
							 RAMres 	when "010",
							 VADDres when "011",
							 DOTres	when "100",
							 x"0000" when others;
							 
	 ALU : ALUP port map (
				IN1 		=> ReadDataA,
				IN2 		=> ALUInputB,
				ALUSel 	=> ALUSel,
				z			=> z,
				res		=> ALUres
	 );
	 
	 	
	ExtendedConst <= std_logic_vector(
		 resize(signed(Immediate6), 16)
	);
	 
	 with ALUconst select 
		ALUInputB <=   ReadDataB 		when '0',
							ExtendedConst 	when '1',
							ReadDataB 		when others;
							
	RAM_inst : data_ram
    port map (
        clk       => clk,
        Address   => RAMAddress,
        WriteData => ReadDataB,
        DataOut   => RAMres,
		  memWrite => RAMWriteEnable
    );
	 
	 RELU_inst : relu_unit port map (
        Rs         => ReadDataA,
        RELUresult => ReluRes
    );

	VADD_inst : vadd_unit port map (
			  A          => ReadDataA,
			  B          => ReadDataB,
			  VADDResult => VADDres
		 );

	DOT_inst : dot_unit port map (
			  A         => ReadDataA,
			  B         => ReadDataB,
			  DOTResult => DOTres
		 );
		 
	RAMWriteEnable <= memWrite and not reset;
			 
end Integrate;
