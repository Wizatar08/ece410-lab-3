----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 09/26/2026 09:42:16 PM
-- Design Name: 
-- Module Name: scrambler - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity extension_unit is
    Port ( input_bits : in STD_LOGIC_VECTOR (24 downto 0);
           control_bits : in STD_LOGIC_VECTOR (2 downto 0);
           parity_bit : in STD_LOGIC;
           extended : out STD_LOGIC_VECTOR (31 downto 0));
end extension_unit;

architecture Behavioral of extendsion_uint is

    signal new_control_bits : STD_LOGIC_VECTOR(2 downto 0);
    signal sign_bit : STD_LOGIC;

    BEGIN

        -- Find the correct control bits, invert if parity bit = 1
        new_control_bits(0) <= (not control_bits(0)) when parity_bit = '1' else control_bits(0);
        new_control_bits(1) <= (not control_bits(1)) when parity_bit = '1' else control_bits(1);
        new_control_bits(2) <= (not control_bits(2)) when parity_bit = '1' else control_bits(2);
        sign_bit <= input_bits(24);

        extend_case: PROCESS(new_control_bits, input_bits)

        BEGIN

            CASE new_control_bits IS
                when "000" =>
                    extended <= (others => '0');
                when "001" =>
                    extended <= input_bits(24 downto 5) & (11 downto 0 => '0');
                when "010" =>
                    extended <= (31 downto 12 => sign_bit) & input_bits(24 downto 13);
                when "011" =>
                    extended <=  input_bits(23) & input_bits(17 downto 13) & (25 downto 0 => '0');
                when "100" =>
                    extended <= (31 downto 12 => sign_bit) & input_bits(24 downto 18) & input_bits(4 downto 0);
                when "101" =>
                    extended <= (31 downto 13 => sign_bit) & input_bits(24) & input_bits(0) & input_bits(23 downto 18) & input_bits(4 downto 1) & '0';
                when "110" =>
                    extended <= (31 downto 21 => sign_bit) & input_bits(24) & input_bits(12 downto 5) & input_bits(13) & input_bits(23 downto 14) & '0';
                when others =>
                    extended <= (others => '1');
            END CASE;
        END PROCESS extend_case;


end Behavioral;
