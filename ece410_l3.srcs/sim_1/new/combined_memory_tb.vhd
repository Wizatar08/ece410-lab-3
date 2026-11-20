----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/20/2026 03:19:03 PM
-- Design Name: 
-- Module Name: combined_memory_tb - Behavioral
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

entity combined_memory_tb is
end combined_memory_tb;

architecture Behavioral of combined_memory_tb is
    signal clock_period : time := 10ns;
    signal clock : std_logic := '0';
    signal write_en : std_logic := '0';
    signal address : std_logic_vector(31 downto 0) := x"00000000";
    signal write_data : std_logic_vector(31 downto 0) := x"00000000";
    signal data : std_logic_vector(31 downto 0) := x"00000000";
begin

    memory : entity work.combined_mem(rtl)
        port map(
            clock => clock, write_en => write_en, address => address, write_data => write_data, data => data
        );
        
    process 
begin
        clock <= not(clock);
        wait for clock_period/2;
    end process;
    
    process begin
        write_en <= '0';
        address <= x"00000104";
        
        wait for 3*clock_period/4;
        
        
        
        
    end process;

end Behavioral;
