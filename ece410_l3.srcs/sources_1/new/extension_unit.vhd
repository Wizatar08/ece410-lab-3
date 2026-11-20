----------------------------------------------------------------------------------
-- Company: University of Alberta
-- Engineer: Matthew Chin (1799891), Kiyoshi Jim (1806660)
-- 
-- Create Date: 09/26/2026 09:42:16 PM
-- Design Name: Extension Unit
-- Module Name: scrambler - Behavioral
-- Project Name: ECE 410 - Lab 3: Part 1
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity ext_unit is
    Port ( instr : in STD_LOGIC_VECTOR (24 downto 0);
           imm_sel : in STD_LOGIC_VECTOR (2 downto 0);
--           parity_bit : in STD_LOGIC;
           imm_ext : out STD_LOGIC_VECTOR (31 downto 0));
end ext_unit;

architecture Behavioral of ext_unit is

--    signal new_control_bits : STD_LOGIC_VECTOR(2 downto 0);
    signal sign_bit : STD_LOGIC;
    constant I_TYPE : std_logic_vector(2 downto 0) := "010";
    constant U_TYPE : std_logic_vector(2 downto 0) := "011";
    constant S_TYPE : std_logic_vector(2 downto 0) := "100";
    constant B_TYPE : std_logic_vector(2 downto 0) := "101";
    constant J_TYPE : std_logic_vector(2 downto 0) := "110";

    BEGIN

        -- Find the correct control bits, invert if parity bit = 1
--        new_control_bits(0) <= (not control_bits(0)) when parity_bit = '1' else control_bits(0);
--        new_control_bits(1) <= (not control_bits(1)) when parity_bit = '1' else control_bits(1);
--        new_control_bits(2) <= (not control_bits(2)) when parity_bit = '1' else control_bits(2);

        extend_case: PROCESS(imm_sel, instr)
            variable sign_bit_int : std_logic;
        BEGIN
            sign_bit_int := instr(24);

            CASE imm_sel IS
--                when "000" =>
--                    imm_ext <= (others => '0');
--                when "001" =>
--                    imm_ext <= instr(24 downto 5) & (11 downto 0 => '0');
                when I_TYPE =>
                    imm_ext <= (31 downto 12 => sign_bit_int) & instr(24 downto 13);
                when U_TYPE =>
                    imm_ext <= instr(24 downto 5) & (11 downto 0 => '0');
                when S_TYPE =>
                    imm_ext <= (31 downto 12 => sign_bit_int) & instr(24 downto 18) & instr(4 downto 0);
                when B_TYPE =>
                    imm_ext <= (31 downto 13 => sign_bit_int) & instr(24) & instr(0) & instr(23 downto 18) & instr(4 downto 1) & '0';
                when J_TYPE =>
                    imm_ext <= (31 downto 21 => sign_bit_int) & instr(24) & instr(12 downto 5) & instr(13) & instr(23 downto 14) & '0';
                when others =>
                    imm_ext <= (others => '0');
            END CASE;
            sign_bit <= sign_bit_int;
            
        END PROCESS extend_case;


end Behavioral;
