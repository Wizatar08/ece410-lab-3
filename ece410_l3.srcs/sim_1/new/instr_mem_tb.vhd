----------------------------------------------------------------------------------
-- Company: University of Alberta
-- Engineer: Matthew Chin (1799891), Kiyohi Jim (1806660)
-- 
-- Create Date: 11/05/2026 09:17:20 PM
-- Design Name: Instruction Memory Testbench
-- Module Name: instr_mem_tb - Behavioral
-- Project Name: ECE 410 - Lab 3: Part 1
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity instr_mem_tb is
end instr_mem_tb;

architecture Behavioral of instr_mem_tb is
    SIGNAL address : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL data    : STD_LOGIC_VECTOR(31 DOWNTO 0);
    
    SIGNAL clk_period : time := 10 ns;
begin
    
    instr_mem : ENTITY WORK.instr_mem(rtl)
        PORT MAP (
            address => address, data => data
        );
        
    process begin
        address <= x"00000000";
                
        wait for clk_period / 2;
        
        assert data = x"00452583"
        report "Address 0x0 test case failed"
        severity error;
        
        wait for clk_period / 2;
        
        address <= x"00000008";
                
        wait for clk_period / 2;
        
        assert data = x"00C02603"
        report "Address 0x8 test case failed"
        severity error;
        
        wait for clk_period / 2;
        
        address <= x"00000009";
                
        wait for clk_period / 2;
        
        assert data = x"B300C026"
        report "Address 0x9 test case failed"
        severity error;
                
        wait for clk_period / 2;
        
        address <= x"00000100";
                
        wait for clk_period / 2;
        
        assert data = x"00000000"
        report "Address 0x100 test case failed"
        severity error;
        
        wait;
        
    
    end process;

end Behavioral;
