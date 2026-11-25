----------------------------------------------------------------------------------
-- Company: University of Alberta
-- Engineer: Matthew Chin (1799891), Kiypshi Jim (1806660)
-- 
-- Create Date: 11/24/2026 11:39:28 AM
-- Design Name: Multi-Cycle CPU Package Resources
-- Module Name: multi_cycle_pkg - Behavioral
-- Project Name: ECE 410 - Lab 3
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package multi_cycle_pkg is
    TYPE instr IS (LW, SW, ADD, SUB, BEQ, BNE, ADDI, SLLI, SRLI, XORR, NOP, HALT);
    
    TYPE state_type IS (
        RESET_INIT,
        FETCH,
        DECODE,
        MEM_ADR,
        MEM_READ,
        MEM_WB,
        ALU_WB,
        MEM_W,
        BRANCH,
        HALTED
    );
end package multi_cycle_pkg;
