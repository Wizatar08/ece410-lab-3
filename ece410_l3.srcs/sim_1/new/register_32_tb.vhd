----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/20/2026 03:58:00 PM
-- Design Name: 
-- Module Name: register_32_tb - Behavioral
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

entity register_32_tb is
end register_32_tb;

architecture Behavioral of register_32_tb is
    signal clock_period : time := 10ns;
    signal clock : std_logic := '0';
    signal write_en : std_logic := '0';
    signal write_data : std_logic_vector(31 downto 0) := x"00000000";
    signal data : std_logic_vector(31 downto 0) := x"00000000";
begin

    register_32 : entity work.register_32(behavioral)
        port map(
            clock => clock, write_en => write_en, write_data => write_data, data => data
        );

    process begin
        clock <= not(clock);
        wait for clock_period/2;
    end process;
    
    process begin
        write_en <= '1';
        write_data <= x"00556678";
        wait for 3*clock_period/4;
            
        assert data = x"00556678" report "Next data should be 00556678" severity error;
        
        write_data <= x"11112222";
        write_en <= '0';
        wait for clock_period;
        
        assert data = x"00556678" report "Next data should stay at 00556678" severity error;
        
        write_en <= '1';
        wait for clock_period;
        assert data = x"11112222" report "Next data should stay at 11112222" severity error;
        
        wait;        
        
    end process;

end Behavioral;
