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
        -- Encryption Algorithm
        --------------------------------------------------
        -- Initialize loop counters and sum
        0   => x"13", 1   => x"06", 2   => x"00", 3   => x"00", -- addi x12, x0, 0      (counter i = 0)
        4   => x"13", 5   => x"07", 6   => x"00", 7   => x"00", -- addi x14, x0, 0      (sum = 0)
        8   => x"93", 9   => x"06", 10  => x"00", 11  => x"02", -- addi x13, x0, 32     (max count = 32)

        -- Load inputs, delta, and key from data memory
        12  => x"83", 13  => x"22", 14  => x"00", 15  => x"10", -- lw   x5,  256(x0)    (v0)
        16  => x"03", 17  => x"23", 18  => x"40", 19  => x"10", -- lw   x6,  260(x0)    (v1)
        20  => x"83", 21  => x"23", 22  => x"80", 23  => x"10", -- lw   x7,  264(x0)    (delta)
        24  => x"03", 25  => x"24", 26  => x"C0", 27  => x"10", -- lw   x8,  268(x0)    (k0)
        28  => x"83", 29  => x"24", 30  => x"00", 31  => x"11", -- lw   x9,  272(x0)    (k1)
        32  => x"03", 33  => x"25", 34  => x"40", 35  => x"11", -- lw   x10, 276(x0)    (k2)
        36  => x"83", 37  => x"25", 38  => x"80", 39  => x"11", -- lw   x11, 280(x0)    (k3)

        -- Loop entry check (PC = 40): If i == 32, jump +84 bytes to PC = 124
        40  => x"63", 41  => x"0A", 42  => x"D6", 43  => x"04", -- beq  x12, x13, 84

        -- Loop body (PC = 44 to 116)
        44  => x"13", 45  => x"06", 46  => x"16", 47  => x"00", -- addi x12, x12, 1     (i++)
        48  => x"33", 49  => x"07", 50  => x"77", 51  => x"00", -- add  x14, x14, x7    (sum += delta)

        -- Update v0
        52  => x"93", 53  => x"17", 54  => x"43", 55  => x"00", -- slli x15, x6, 4
        56  => x"B3", 57  => x"87", 58  => x"87", 59  => x"00", -- add  x15, x15, x8
        60  => x"33", 61  => x"08", 62  => x"E3", 63  => x"00", -- add  x16, x6, x14
        64  => x"B3", 65  => x"C7", 66  => x"07", 67  => x"01", -- xor  x15, x15, x16
        68  => x"13", 69  => x"58", 70  => x"53", 71  => x"00", -- srli x16, x6, 5
        72  => x"33", 73  => x"08", 74  => x"98", 75  => x"00", -- add  x16, x16, x9
        76  => x"B3", 77  => x"47", 78  => x"F8", 79  => x"00", -- xor  x15, x16, x15
        80  => x"B3", 81  => x"82", 82  => x"F2", 83  => x"00", -- add  x5,  x5, x15

        -- Reset R16
        84  => x"33", 85  => x"08", 86  => x"08", 87  => x"41", -- sub  x16, x16, x16

        -- Update v1
        88  => x"93", 89  => x"97", 90  => x"42", 91  => x"00", -- slli x15, x5, 4
        92  => x"B3", 93  => x"87", 94  => x"A7", 95  => x"00", -- add  x15, x15, x10
        96  => x"33", 97  => x"88", 98  => x"E2", 99  => x"00", -- add  x16, x5, x14
        100 => x"B3", 101 => x"C7", 102 => x"07", 103 => x"01", -- xor  x15, x15, x16
        104 => x"13", 105 => x"D8", 106 => x"52", 107 => x"00", -- srli x16, x5, 5
        108 => x"33", 109 => x"08", 110 => x"B8", 111 => x"00", -- add  x16, x16, x11
        112 => x"B3", 113 => x"47", 114 => x"F8", 115 => x"00", -- xor  x15, x16, x15
        116 => x"33", 117 => x"03", 118 => x"F3", 119 => x"00", -- add  x6,  x6, x15

        -- Branch back to PC = 40 (offset = -80 = 0xFFB0)
        120 => x"E3", 121 => x"18", 122 => x"D6", 123 => x"FA", -- bne  x12, x13, -80

        -- Store encrypted data back and halt (PC = 124 to 132)
        124 => x"23", 125 => x"20", 126 => x"50", 127 => x"10", -- sw   x5,  256(x0)
        128 => x"23", 129 => x"22", 130 => x"60", 131 => x"10", -- sw   x6,  260(x0)
        132 => x"7F", 133 => x"00", 134 => x"00", 135 => x"00", -- halt

        --------------------------------------------------
        -- DATA SECTION (Little-Endian)
        --------------------------------------------------
        -- Plaintext: v0 = 0xFEEDFACE, v1 = 0xDEADBEEF
        256 => x"CE", 257 => x"FA", 258 => x"ED", 259 => x"FE", -- v0
        260 => x"EF", 261 => x"BE", 262 => x"AD", 263 => x"DE", -- v1

        -- Delta: 0x9E3779B9
        264 => x"B9", 265 => x"79", 266 => x"37", 267 => x"9E", -- delta

        -- Key: k0=0x00112233, k1=0x44556677, k2=0x8899AABB, k3=0xCCDDEEFF
        268 => x"33", 269 => x"22", 270 => x"11", 271 => x"00", -- k0
        272 => x"77", 273 => x"66", 274 => x"55", 275 => x"44", -- k1
        276 => x"BB", 277 => x"AA", 278 => x"99", 279 => x"88", -- k2
        280 => x"FF", 281 => x"EE", 282 => x"DD", 283 => x"CC", -- k3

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
