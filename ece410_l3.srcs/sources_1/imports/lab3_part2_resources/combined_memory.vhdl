------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : data_memory.vhdl
-- Authors     : Antonio Alejandro Andara Lara
-- Date        : 23-Oct-2025
------------------------------------------------------------------------
-- Description  : 1 KB data memory with 32-bit read/write interface.
--                Supports synchronous writes and asynchronous reads.
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY combined_mem IS
    PORT (
        clock      : IN STD_LOGIC;
        write_en   : IN STD_LOGIC;
        address    : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        write_data : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        data       : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    );
END ENTITY;

ARCHITECTURE rtl OF combined_mem IS

    -- Byte-addressable RAM
    TYPE memory_data IS ARRAY (0 TO 1023) OF STD_LOGIC_VECTOR(7 DOWNTO 0);

    SIGNAL RAM : memory_data := (
        --------------------------------------------------
        -- BASE PROGRAM
        --------------------------------------------------
--        0 => x"83", 1 => x"23", 2 => x"00", 3 => x"10",     -- lw x7, 256(x0)
--        4 => x"03", 5 => x"24", 6 => x"40", 7 => x"10",     -- lw x8, 260(x0)        
--        8 => x"33", 9 => x"03", 10 => x"73", 11 => x"00",   -- add x6, x6, x7
--        12 => x"23", 13 => x"24", 14 => x"60", 15 => x"10", -- sw x6, 264(x0)
--        16 => x"63", 17 => x"04", 18 => x"83", 19 => x"00", -- beq x6, x8, 8
--        20 => x"E3", 21 => x"0A", 22 => x"00", 23 => x"FE", -- beq x0, x0, -12
--        24 => x"03", 25 => x"25", 26 => x"80", 27 => x"10", -- lw x10, 264(x0)


        --------------------------------------------------
        -- NEW TESTING PROGRAM (NON-HALT)
        --------------------------------------------------
--        0 => x"83", 1 => x"23", 2 => x"00", 3 => x"10",     -- lw x7, 256(x0)       (R7 = 1)                        5 Cyckes
--        4 => x"03", 5 => x"24", 6 => x"40", 7 => x"10",     -- lw x8, 260(x0)       (R8 = 5)                        5 Cycles
--        8 => x"93", 9 => x"83", 10 => x"43", 11 => x"00",   -- addi x7, x7, 4       (R7 = 5)                        3 Cycles
--        12 => x"93", 13 => x"93", 14 => x"43", 15 => x"00", -- slli x7, x7, 4       (R7 = 0x50)                     3 Cycles
--        16 => x"93", 17 => x"D3", 18 => x"43", 19 => x"00", -- srli x7, x7, 4       (R7 = 5)                        3 Cycles
--        20 => x"B3", 21 => x"83", 22 => x"83", 23 => x"40", -- sub x7, x7, x8       (R7 = 0)                        3 Cycles
--        24 => x"B3", 25 => x"C3", 26 => x"83", 27 => x"00", -- xor x7, x7, x8       (R7 = 5)                        3 Cycles
--        28 => x"63", 29 => x"94", 30 => x"83", 31 => x"00", -- bne x7, x8, 8        (Not taken -> PC = 32)          3 Cycles
--        32 => x"93", 33 => x"83", 34 => x"43", 35 => x"00", -- addi x7, x7, 4       (R7 = 9)                        3 Cycles
--        36 => x"63", 37 => x"94", 38 => x"83", 39 => x"00", -- bne x7, x8, 8        (Taken -> jumps to PC = 44)     3 Cycles
--        40 => x"13", 41 => x"00", 42 => x"00", 43 => x"00", -- addi x0, x0, 0       (nop - skipped)                 3 Cycles
--        44 => x"23", 45 => x"24", 46 => x"70", 47 => x"10", -- sw x7, 264(x0)       (Mem[264] = 9)                  4 Cycles
--        48 => x"03", 49 => x"25", 50 => x"80", 51 => x"10", -- lw x10, 264(x0)                                      5 Cycles
        -- TOTAL: 46 Cycles
        --------------------------------------------------
        
        --------------------------------------------------
        -- NEW TESTING PROGRAM (HALT)
        --------------------------------------------------
        0 => x"83", 1 => x"23", 2 => x"00", 3 => x"10",     -- lw x7, 256(x0)       (R7 = 1)
        4 => x"03", 5 => x"24", 6 => x"40", 7 => x"10",     -- lw x8, 260(x0)       (R8 = 5)
        8 => x"7F", 9 => x"00", 10 => x"00", 11 => x"00",   -- halt                 (Stops execution)
        12 => x"93", 13 => x"83", 14 => x"43", 15 => x"00", -- addi x7, x7, 4       (R7 = 5)
        16 => x"93", 17 => x"93", 18 => x"43", 19 => x"00", -- slli x7, x7, 4       (R7 = 0x50)
        20 => x"93", 21 => x"D3", 22 => x"43", 23 => x"00", -- srli x7, x7, 4       (R7 = 5)
        24 => x"B3", 25 => x"83", 26 => x"83", 27 => x"40", -- sub x7, x7, x8       (R7 = 0)
        28 => x"B3", 29 => x"C3", 30 => x"83", 31 => x"00", -- xor x7, x7, x8       (R7 = 5)
        32 => x"63", 33 => x"94", 34 => x"83", 35 => x"00", -- bne x7, x8, 8        (Not taken -> PC = 36)
        36 => x"93", 37 => x"83", 38 => x"43", 39 => x"00", -- addi x7, x7, 4       (R7 = 9)
        40 => x"63", 41 => x"94", 42 => x"83", 43 => x"00", -- bne x7, x8, 8        (Taken -> jumps to PC = 48)
        44 => x"13", 45 => x"00", 46 => x"00", 47 => x"00", -- addi x0, x0, 0       (nop - skipped)
        48 => x"23", 49 => x"24", 50 => x"70", 51 => x"10", -- sw x7, 264(x0)       (Mem[264] = 9)
        52 => x"03", 53 => x"25", 54 => x"80", 55 => x"10", -- lw x10, 264(x0)
        --------------------------------------------------

        
        -- DATA
        --------------------------------------------------
        256 => x"01", 257 => x"00", 258 => x"00", 259 => x"00", -- x"00000001"
        260 => x"05", 261 => x"00", 262 => x"00", 263 => x"00", -- x"00000005"
        OTHERS => (OTHERS => '0')
    );
    SIGNAL addr_int : INTEGER := 0;

BEGIN
    addr_int <= to_integer(unsigned(address(9 DOWNTO 0))); -- Address conversion fits 1 KB

    PROCESS (clock)
    BEGIN
        IF rising_edge(clock) AND write_en = '1' THEN
            RAM(addr_int)     <= write_data(7 DOWNTO 0);
            RAM(addr_int + 1) <= write_data(15 DOWNTO 8);
            RAM(addr_int + 2) <= write_data(23 DOWNTO 16);
            RAM(addr_int + 3) <= write_data(31 DOWNTO 24);
        END IF;
    END PROCESS;

    -- read 4 consecutive bytes form one 32-bit word
    data <= RAM(addr_int + 3) &
            RAM(addr_int + 2) &
            RAM(addr_int + 1) &
            RAM(addr_int);

END ARCHITECTURE rtl;
