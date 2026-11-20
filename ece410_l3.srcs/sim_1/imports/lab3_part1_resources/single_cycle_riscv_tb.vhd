----------------------------------------------------------------------------------
-- Company: University Of Alberta
-- Engineer: Matthew Chin (1799891), Kiyoshi Jim (1806660)
-- 
-- Create Date: 11/20/2026 09:29:21 PM
-- Design Name:  Single Cycle RISC-V Testbench
-- Module Name: - single_cycle_riscv_tb Behavioral
-- Project Name: ECE 410 Lab 3 - Part 1
----------------------------------------------------------------------------------


LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY single_cycle_riscv_tb IS
END ENTITY;

ARCHITECTURE tb OF single_cycle_riscv_tb IS

    -- DUT port signals
    SIGNAL clk_period   : TIME                          := 10ns;
    SIGNAL clock        : STD_LOGIC                     := '0';
    SIGNAL out_data     : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');

BEGIN

    -- DUT instance
    DUT : ENTITY work.single_cycle_riscv(structural)
        PORT MAP(
            clock    => clock,
            out_data => out_data
        );

    

    clk_process : PROCESS
    BEGIN
        wait for clk_period;
        clock <= not(clock);
    END PROCESS;
    
    testing: PROCESS
    BEGIN
        wait for 1ns;
    
        report "TV1 - lw x11, 4(x10)";
        assert (out_data = x"12345678") report "TV1 Failed" severity error;
        wait for clk_period;
        
        report "TV2 - sw x11, 8(x10)";
        assert (out_data = x"DEADBEEF") report "TV2 Failed" severity error;
        wait for 2*clk_period;
        
        report "TV3 - lw x12, 12(x0)";
        assert (out_data = x"11111111") report "TV3 Failed" severity error;
        wait for 2*clk_period;
        
        report "TV4 - add x13, x12, x11";
        assert (out_data = x"23456789") report "TV4 Failed" severity error;
        wait for 2*clk_period;
        
        report "TV5 - beq x13, x11, 8";
        assert (out_data = x"11111111") report "TV5 Failed" severity error;
        wait for 2*clk_period;
        
        report "TV6 - beq x10, x10, 8";
        assert (out_data = x"00000000") report "TV6 Failed" severity error;
        wait for 2*clk_period;
        
        -- TV7 Skipped, Instruction Skipped
        
        report "TV8 - add x11, x13, x12";
        assert (out_data = x"3456789A") report "TV8 Failed" severity error;
        
        wait;
    
    END PROCESS;
    

END ARCHITECTURE;
