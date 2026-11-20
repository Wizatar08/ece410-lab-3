------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : instruction_memory.vhdl
-- Authors     : Antonio Alejandro Andara Lara
-- Date        : 23-Oct-2025
------------------------------------------------------------------------
-- Description  : 1 KB instruction memory (ROM) storing a simple RISC-V program.
--                Provides 32-bit instruction fetch based on byte address.
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY instr_mem IS
    PORT (
        address : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        data    : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    );
END ENTITY;

ARCHITECTURE rtl OF instr_mem IS

    -- Byte-addressable ROM
    TYPE memory_data IS ARRAY (0 TO 1023) OF STD_LOGIC_VECTOR(7 DOWNTO 0);
    CONSTANT ROM : memory_data := (
        -- Program (little-endian)
        
        -- All registers initialized to hold all 0's
        -- INST1: Load a word into register 11 from address (register 10 value + 4 = 4).
        -- INST2: Store a word that is currently in register 11 into (register 10 value + 8 = 8)
        -- INST3: Load a word into register 12 from address (register 0 value + 12 = 12)
        -- INST4: Add the values that were in register 11 and 12 together and store in register 13.
        0 => x"83",   1 => x"25",  2 => x"45",  3 => x"00", -- lw x11, 4(x10)       [Register 11 updated to 0x12345678 and is outputted]
        4 => x"23",   5 => x"24",  6 => x"B5",  7 => x"00", -- sw x11, 8(x10)       [Memory updated @ addr. 8 updated to 0x12345678, output data that was at addr. 8 previously = 0xDEADBEEF]
        8 => x"03",   9 => x"26", 10 => x"C0", 11 => x"00", -- lw x12, 12(x0)       [Register 12 updated to 0x11111111, from addr. 12, output 0x11111111]
        12 => x"B3", 13 => x"06", 14 => x"B6", 15 => x"00", -- add x13, x12, x11    [Register 13 now contains 0x23456789 and is outputted]
        
        -- Branch Testing (ADDITION)
        -- INST5: Evaluate the values in register 13 and 11, not equal, dont branch, next instruction is another branch
        -- INST6: Evaluate the values in register 10 and itself again, equal, branch to last instruction
        -- ISNT7: Instruction gets skipped!
        -- INST8: Add the values that were in register 13 and 12 together and store in register 11.
        16 => x"63", 17 => x"84", 18 => x"B6", 19 => x"00", -- beq x13, x11, 8      [No branching, outputting difference of register 11 and 12 value of 0x11111111]
        20 => x"63", 21 => x"04", 22 => x"A5", 23 => x"00", -- beq x10, x10, 8      [Branch occurs, outputs difference of register 10 values, 0x00000000]
        24 => x"B3", 25 => x"86", 26 => x"B6", 27 => x"00", -- add x13, x13, x11    [Instruction Skipped, no output]
        28 => x"B3", 29 => x"85", 30 => x"C6", 31 => x"00", -- add x11, x13, x12    [Register 11 now has 0x23456789 + 0x11111111 = 0x3456789A]

        OTHERS => (OTHERS => '0')
    );

    SIGNAL addr_int : INTEGER := 0;

BEGIN
    addr_int <= to_integer(unsigned(address(9 DOWNTO 0))); -- Address conversion fits 1 KB of ROM

    -- read 4 consecutive bytes form one 32-bit word
    data <= ROM(addr_int + 3) &
            ROM(addr_int + 2) &
            ROM(addr_int + 1) &
            ROM(addr_int);

END ARCHITECTURE rtl;
