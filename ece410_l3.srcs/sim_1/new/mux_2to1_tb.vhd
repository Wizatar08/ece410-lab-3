----------------------------------------------------------------------------------
-- Company: University Of Alberta
-- Engineer: Matthew Chin (1799891), Kiyoshi Jim (1806660)
-- 
-- Create Date: 11/05/2026 09:29:21 PM
-- Design Name:  Mux 2:1 Testbench
-- Module Name: - mux2to1_tb Behavioral
-- Project Name: ECE 410 Lab 3 - Part 1
----------------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY mux_2to1_tb IS
END ENTITY;

architecture Behavioral of mux_2to1_tb is
    signal clk_period : time := 10 ns;
    signal input0 : std_logic_vector(31 downto 0) := x"7F7F7F7F";
    signal input1 : std_logic_vector(31 downto 0) := x"12121212";
    signal sel_tb : std_logic;
    signal mux_out : std_logic_vector(31 downto 0);
    
    begin
        
        mux : entity work.mux_2to1(Behavioral) 
              port map (in0 => input0, in1 => input1, out_y => mux_out, sel => sel_tb);
        
        testing : process 
            begin
            
                report "TV1";
                sel_tb <= '0';
                wait for clk_period;
                assert (mux_out = x"7F7F7F7F") report "TV1: Failure" severity error;
                
                report "TV2";
                sel_tb <= '1';
                wait for clk_period;
                assert (mux_out = x"12121212") report "TV2: Failure" severity error;
                wait;
        end process testing;
end Behavioral;