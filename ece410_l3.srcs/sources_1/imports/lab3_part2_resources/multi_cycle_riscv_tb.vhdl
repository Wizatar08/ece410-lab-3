------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : multi_cycle_riscv_tb.vhdl
-- Authors     : Antonio Alejandro Andara Lara
-- Date        : 23-Oct-2025
------------------------------------------------------------------------
-- Description  : Testbench for the multi cycle RISC-V CPU core
--                Program is preloaded in the combined memory module
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE work.multi_cycle_pkg.ALL;

ENTITY multi_cycle_riscv_tb IS
END ENTITY;

ARCHITECTURE tb OF multi_cycle_riscv_tb IS

    SIGNAL clock        : STD_LOGIC                     := '0';
    SIGNAL reset        : STD_LOGIC                     := '0';
    SIGNAL result       : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL instr_code   : instr;
    SIGNAL cpu_state    : state_type;

BEGIN

    DUT : ENTITY work.multi_cycle_riscv(structural)
        PORT MAP(
            clock       => clock,
            reset       => reset,
            result      => result,
            instr_code  => instr_code,
            cpu_state   => cpu_state
        );

--    non_halt_test : PROCESS IS BEGIN
--        reset <= '1';
--        WAIT FOR 1 ns;
--        reset <= '0';
--        WAIT FOR 1 ns;
--        FOR i IN 0 TO 40 LOOP
--            clock <= '1';
--            WAIT FOR 2 ns;
--            clock <= '0';
--            WAIT FOR 2 ns;
--        END LOOP;
--        WAIT;
--    END PROCESS non_halt_test;
    
    halt_test : PROCESS IS BEGIN
        reset <= '1';
        WAIT FOR 2 ns;
        reset <= '0';
        WAIT FOR 2 ns;
        
        -- Go through the first 12 cycles (the first 2 LW instructions = 10 Cycles)
        -- The halt instruction needs to be decoded so from FETCH => DECODE, 2 cycles
        FOR i IN 0 TO 11 LOOP
            clock <= '1';
            WAIT FOR 4 ns;
            clock <= '0';
            WAIT FOR 4 ns;
        END LOOP;
        
        -- Will encounter a HALT instruction next, wait for 5 Cycles
        -- Should observe that the PC does not change or the output
        FOR i IN 0 to 4 LOOP
            clock <= '1';
            WAIT FOR 4 ns;
            clock <= '0';
            IF i /= 4 then
                WAIT FOR 4 ns;
            END IF;
        END LOOP;
        
        -- Apply reset signal to stop HALT instruction
        reset <= '1';
        WAIT FOR 2 ns;
        reset <= '0';
        WAIT FOR 2 ns;
        
        -- Loop for the rest of the instructions, 34 Cycles remaining
        FOR i IN 0 TO 33 LOOP
            clock <= '1';
            WAIT FOR 4 ns;
            clock <= '0';
            WAIT FOR 4 ns;
        END LOOP;
            
        
        WAIT;
    END PROCESS halt_test;

END ARCHITECTURE;
