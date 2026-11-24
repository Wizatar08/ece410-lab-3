----------------------------------------------------------------------------------
-- Company: University Of Alberta
-- Engineer: Matthew Chin (1799891), Kiyoshi Jim (1806660)
-- 
-- Create Date: 11/05/2026 09:29:21 PM
-- Design Name:  ALU Module Testbench
-- Module Name: - alu_tb Behavioral
-- Project Name: ECE 410 Lab 3 - Part 1
----------------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY alu_tb IS
END ENTITY;

architecture Behavioral of alu_tb is
    SIGNAL src_a     : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL src_b     : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL alu_ctrl  : STD_LOGIC_VECTOR(2 DOWNTO 0);
    SIGNAL result    : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL zero_flag : STD_LOGIC;
    
    signal clk_period : time := 10 ns;
begin
    alu : ENTITY WORK.alu(Behavioral)
        port map (
            src_a => src_a, src_b => src_b, alu_ctrl => alu_ctrl, result => result, zero_flag => zero_flag
        );
        
    process begin
        alu_ctrl <= "001";
        src_a <= x"BA643563";
        src_b <= x"FF00FF02";
                
        wait for clk_period / 2;
        
        assert result = x"BA003502"
        report "AND test case result failed"
        severity error;
        assert zero_flag = '0'
        report "AND test case zero flag failed"
        severity error;
                
        wait for clk_period / 2;
        
        alu_ctrl <= "010";
        src_a <= x"43016733";
        src_b <= x"0095FFCC";
                
        wait for clk_period / 2;
        
        assert result = x"4395FFFF"
        report "OR test case result failed"
        severity error;
        assert zero_flag = '0'
        report "OR test case zero flag failed"
        severity error;
                
        wait for clk_period / 2;
        
        alu_ctrl <= "011";
        src_a <= x"00F566CC";
        src_b <= x"F1F1CCCC";
                
        wait for clk_period / 2;
        
        assert result = x"F104AA00"
        report "XOR test case result failed"
        severity error;
        assert zero_flag = '0'
        report "XOR test case zero flag failed"
        severity error;
                
        wait for clk_period / 2;
        
        alu_ctrl <= "100";
        src_a <= x"0011BB00";
        src_b <= x"450F50FF";
                
        wait for clk_period / 2;
        
        assert result = x"45210BFF"
        report "Addition test case result failed"
        severity error;
        assert zero_flag = '0'
        report "Addition test case zero flag failed"
        severity error;
                
        wait for clk_period / 2;
        
        alu_ctrl <= "101";
        src_a <= x"67676767";
        src_b <= x"14141414";
                
        wait for clk_period / 2;
        
        assert result = x"53535353"
        report "Subtraction test case result failed"
        severity error;
        assert zero_flag = '0'
        report "Subtraction test case zero flag failed"
        severity error;
                
        wait for clk_period / 2;
        
        alu_ctrl <= "111";
        src_a <= x"67676767";
        src_b <= x"14141414";
                
        wait for clk_period / 2;
        
        assert result = x"00000000"
        report "Zeros test case result failed"
        severity error;
        assert zero_flag = '1'
        report "Zeros test case zero flag failed"
        severity error;
                
        wait for clk_period / 2;
        
        alu_ctrl <= "101";
        src_a <= x"5656BEBE";
        src_b <= x"5656BEBE";
                
        wait for clk_period / 2;
        
        assert result = x"00000000"
        report "Subtract to zero test case result failed"
        severity error;
        assert zero_flag = '1'
        report "Subtract to zero test case zero flag failed"
        severity error;
        
        wait for clk_period / 2;
        
        alu_ctrl <= "110"; -- Left Shift Logical
        src_a <= x"FFFFFFFF";
        src_b <= x"00000004";
        
        wait for clk_period / 2;
        
        assert result = x"FFFFFFF0"
        report "LSL test case result failed"
        severity error;
        assert zero_flag = '0'
        report "LSL test case zero flag failed"
        severity error;
        
        wait for clk_period / 2;
        
        alu_ctrl <= "111"; -- Right Shift Logical
        src_a <= x"FFFFFFFF";
        src_b <= x"00000004";
        
        wait for clk_period / 2;
        
        assert result = x"0FFFFFFF"
        report "LSL test case result failed"
        severity error;
        assert zero_flag = '0'
        report "RSL test case zero flag failed"
        severity error;
        
                
        wait;
    
        
    end process;
        
    
    

end Behavioral;