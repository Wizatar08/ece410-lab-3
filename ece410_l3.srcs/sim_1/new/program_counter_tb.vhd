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
    
    signal pc_next : std_logic_vector(31 downto 0);
    signal pc_out_tb : std_logic_vector(31 downto 0);  
    
    begin

        pc : entity work.program_counter(Behavioral)
             port map (clock => clk, pc_next => pc_next, pc_out => pc_out_tb);

        clk_process : process 
            begin
                clk <= not(clk);
                wait for clk_period/2;
        end process clk_process;
        
        testing : process
            begin
                
                report "TV1";
                pc_next <= x"F3F3F3F0";
                assert pc_out_tb = x"F3F3F3F4"
                report "Ur mother"
                severity error;
                
                wait for clk_period;
                
                report "TV2";
                pc_next <= x"F3F3F3F4";
                assert pc_out_tb = x"F3F3F3F8"
                report "Ur mother"
                severity error;
                
                wait for clk_period;
                
                report "TV3";
                pc_next <= x"F3F3F3F8";
                assert pc_out_tb = x"F3F3F3FC"
                report "Ur mother"
                severity error;
                
                wait;
                
                
                
                
        end process testing;

end Behavioral;