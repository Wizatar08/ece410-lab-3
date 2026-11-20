----------------------------------------------------------------------------------
-- Company: University Of Alberta
-- Engineer: Matthew Chin (1799891), Kiyoshi Jim (1806660)
-- 
-- Create Date: 11/05/2026 09:29:21 PM
-- Design Name:  Program Counter Testbench
-- Module Name: - program_counter_tb Behavioral
-- Project Name: ECE 410 Lab 3 - Part 1
----------------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY program_counter_tb IS
END ENTITY;

architecture Behavioral of program_counter_tb is
    signal clk_period : time := 10 ns;
    signal clk : std_logic := '1';
    
    signal write_en : std_logic := '0';
    signal pc_next : std_logic_vector(31 downto 0);
    signal pc_out : std_logic_vector(31 downto 0);  
    
begin

    pc : entity work.pc(Behavioral)
         port map (clock => clk, write_en => write_en, pc_next => pc_next, pc_out => pc_out);

    clk_process : process 
        begin
            clk <= not(clk);
            wait for clk_period/2;
    end process clk_process;
    
    process begin
        
        write_en <= '1';
        pc_next <= x"00001000";
        wait for 3*clk_period/4;
        
        assert pc_out = x"00001000" report "Next address should be 00001000" severity error;
        
        pc_next <= x"00FF00FF";
        write_en <= '0';
        wait for clk_period;
        
        assert pc_out = x"00001000" report "Next address should stay at 00001000" severity error;
        
        write_en <= '1';
        wait for clk_period;
        assert pc_out = x"00FF00FF" report "Next address should stay at 00FF00FF" severity error;
        
        wait;
            
            
    end process;

end Behavioral;