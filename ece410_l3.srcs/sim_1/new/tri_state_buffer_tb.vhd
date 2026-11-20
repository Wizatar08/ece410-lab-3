----------------------------------------------------------------------------------
-- Company: University Of Alberta
-- Engineer: Matthew Chin (1799891), Kiyoshi Jim (1806660)
-- 
-- Create Date: 11/05/2026 09:29:21 PM
-- Design Name:  Tri-State Buffer Testbench
-- Module Name: tri_state_buffer_tb - Behavioral
-- Project Name: ECE 410 Lab 3 - Part 1
----------------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY tri_state_buffer_tb IS
END ENTITY;

architecture Behavioral of tri_state_buffer_tb is
    signal clk_period : time := 10ns;
    signal enable : std_logic;
    signal input, output : std_logic_vector(31 downto 0);
    signal high_imp : std_logic_vector(31 downto 0) := (others => 'Z');
    
    begin
        tri_buffer : entity work.tri_state_buffer(Behavioral)
                     port map(buffer_output => output, buffer_input => input, output_en => enable);
    
        testing : process 
            begin
            
                report "TV1";
                enable <= '0';
                wait for clk_period;
                assert (output = high_imp) report "TV1: Failure" severity error;
            
                report "TV2";
                enable <= '1';
                input <= x"FFEFFEFF";
                wait for clk_period;
                assert (output = x"FFEFFEFF") report "TV2: Failure" severity error;
                
                report "TV3";
                enable <= '0';
                input <= x"07070707";
                wait for clk_period;
                assert (output = high_imp) report "TV3: Failure" severity error;
                
                report "TV4";
                enable <= '1';
                input <= x"07070707";
                wait for clk_period;
                assert (output = x"07070707") report "TV4: Failure" severity error;
                
                wait;
        end process testing;
    
    

end Behavioral;