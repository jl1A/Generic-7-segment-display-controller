----------------------------------------------------------------------------------
-- Company: UFSM
-- Engineer: 
-- 
-- Create Date:    15:13:13 10/21/2025 
-- Design Name: 
-- Module Name:    DisplayController - Behavioral 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
-- Description: 
--
-- Dependencies: 
--
-- Revision: 
-- Revision 0.01 - File Created
-- Additional Comments: 
--
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx primitives in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity DisplayController is
	 generic (	PRC_SPD			: INTEGER	:= 100e6;
					DISPLAY_N		: INTEGER	:= 4
			);
    Port ( 	input : in  STD_LOGIC_VECTOR ((DISPLAY_N * 6) - 1 downto 0);
				clk 	: in 	STD_LOGIC;
				rst 	: in  STD_LOGIC;				
				
				disp	: out STD_LOGIC_VECTOR (6 downto 0);
				ctrl	: out STD_LOGIC_VECTOR (3 downto 0)
				);
end DisplayController;

architecture Behavioral of DisplayController is
	-- Constantes
	constant S_CICLE 		:	integer := PRC_SPD;
	--constant MUX_TIMER 	:	integer := 50e3; -- Para fins de implementação
	constant MUX_TIMER 	:	integer := 10;  -- Para fins de simulação
	
	-- Signals
	signal muxcount	: integer range 0 to MUX_TIMER := 0;
	signal dispout		: STD_LOGIC_VECTOR (6 downto 0);
	signal dispmult	: integer range 0 to DISPLAY_N := 0;
	signal ctrlscn		: STD_LOGIC_VECTOR (DISPLAY_N - 1 downto 0) := (DISPLAY_N - 1 => '1', others => '0');
	

begin
	
	process(clk,rst)
	begin
		if rst = '1' then
			muxcount <= 0;
			dispmult <= 0;
			ctrlscn <= (DISPLAY_N - 1 => '1', others => '0');
			dispout <= (others => '0');
		elsif rising_edge(clk) then
			
			-- Seleção da fatia do display especifico
			dispout(6) <= '0'; -- Zera o bit do ponto
			
			-- verifica o caso do primeiro mult
			if dispmult = 0 then
				dispout(5 downto 0) <= input (5 downto 0); -- Seleciona a primeira fatia
			else
				dispout(5 downto 0) <= input ((dispmult +1 ) * 6 - 1 downto dispmult * 6); -- Seleciona a fatia especificada 
			end if;
			
							-- Troca de display
			ctrlscn <= (others => '0');
         ctrlscn(dispmult) <= '1';
			
			-- Logica de controle de exibição
			if muxcount = MUX_TIMER then
				
				-- Troca fatia da entrada
				if dispmult = 0 then
					dispmult <= DISPLAY_N - 1; -- Reseta para o primeiro display caso seja o ultimo
				else
					dispmult <= dispmult - 1; -- Passa para o proximo display
				end if;
				
				muxcount <= 0;
			else
				muxcount <= muxcount + 1;
			end if;
			
		end if;
		
	end process;
	
	disp <= dispout;
	ctrl <= ctrlscn;
end Behavioral;

