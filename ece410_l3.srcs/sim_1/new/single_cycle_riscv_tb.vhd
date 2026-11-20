----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/20/2026 03:54:31 AM
-- Design Name: 
-- Module Name: single_cycle_riscv_tb - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity single_cycle_riscv_tb is
--  Port ( );
end single_cycle_riscv_tb;

architecture Behavioral of single_cycle_riscv_tb is
    SIGNAL clock_period : TIME := 10ns;
    SIGNAL clock        : STD_LOGIC := '0';
    SIGNAL out_data     : STD_LOGIC_VECTOR(31 DOWNTO 0) := x"00000000";
begin

--    single_cycle_system : entity work.single_cycle_riscv(Structural)
--        port map (
--            clock => clock, out_data => out_data
--        );

    process begin
        clock <= not(clock);
        wait for clock_period/2;
    end process;
    
    process begin
        
    end process;


end Behavioral;
