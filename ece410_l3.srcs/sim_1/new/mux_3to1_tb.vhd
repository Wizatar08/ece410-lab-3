----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/20/2026 03:59:29 PM
-- Design Name: 
-- Module Name: mux_3to1_tb - Behavioral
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

entity mux_3to1_tb is
end mux_3to1_tb;

architecture Behavioral of mux_3to1_tb is
    signal in0 : std_logic_vector(31 downto 0) := x"00000000";
    signal in1 : std_logic_vector(31 downto 0) := x"00000000";
    signal in2 : std_logic_vector(31 downto 0) := x"00000000";
    signal out_y : std_logic_vector(31 downto 0) := x"00000000";
    signal sel : std_logic_vector(1 downto 0) := "00";
begin

    mux_3to1 : entity work.mux_3to1(behavioral)
        port map(
            in0 => in0, in1 => in1, in2 => in2, out_y => out_y, sel => sel
        );
        
    process begin
        in0 <= x"11111111";
        in1 <= x"22222222";
        in2 <= x"33333333";
        sel <= "01";
        
        wait for 5ns;
        
        assert out_y = x"22222222" report "3-1 MUX output should be 22222222" severity error;
        
        wait for 5ns;
        
        sel <= "10";
        
        wait for 5ns;
        
        assert out_y = x"33333333" report "3-1 MUX output should be 33333333" severity error;
        
        wait for 5ns;
        
        in1 <= x"44444444";
        in2 <= x"55555555";
        
        wait for 5ns;
        
        assert out_y = x"55555555" report "3-1 MUX output should be 55555555" severity error;
        
        wait for 5ns;
        
        sel <= "00";
        in2 <= x"66666666";
        
        wait for 5ns;
        
        assert out_y = x"11111111" report "3-1 MUX output should be 11111111" severity error;
        
        wait for 5ns;
        
        sel <= "11";
        
        wait for 5ns;
        
        assert out_y = x"00000000" report "3-1 MUX output should be 00000000" severity error;
        
        wait;
        
    end process;

end Behavioral;
