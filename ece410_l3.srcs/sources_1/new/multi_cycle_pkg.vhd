----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/24/2026 11:39:28 AM
-- Design Name: 
-- Module Name: multi_cycle_pkg - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

package multi_cycle_pkg is
    type instr is (LW, SW, ADD, SUB, BEQ, BNE, ADDI, SLLI, SRLI, XORR, NOP);
end package multi_cycle_pkg;
