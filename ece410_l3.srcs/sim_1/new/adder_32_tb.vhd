----------------------------------------------------------------------------------
-- Company: University Of Alberta
-- Engineer: Matthew Chin (1799891), Kiyoshi Jim (1806660)
-- 
-- Create Date: 11/05/2026 09:29:21 PM
-- Design Name:  Adder32 Testbench
-- Module Name: - adder_32_tb Behavioral
-- Project Name: ECE 410 Lab 3 - Part 1
----------------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY adder_32_tb IS
END ENTITY;

architecture Behavioral of adder_32_tb is
    signal clk_period : time := 10ns;
    signal operand_a, operand_b, sum : std_logic_vector(31 downto 0);
    
    begin
        adder : entity work.adder_32(Behavioral)
                port map (op_a => operand_a, op_b => operand_B, sum => sum);
    
    testing : process
        begin
            -- Convert all operand values to 32 bit unsigned values.
            report "TV1";
            operand_a <= std_logic_vector(to_unsigned(13, 32));
            operand_b <= std_logic_vector(to_unsigned(15, 32));
            wait for clk_period;
            assert (unsigned(sum) = to_unsigned(28,32)) report "TV 1: Failure" severity error;
            
            report "TV2";
            operand_a <= std_logic_vector(to_unsigned(21548, 32));
            operand_b <= std_logic_vector(to_unsigned(879512, 32));
            wait for clk_period;
            assert (unsigned(sum) = to_unsigned(901060,32)) report "TV 2: Failure" severity error;
            
            report "TV3";
            operand_a <= std_logic_vector(to_unsigned(654214, 32));
            operand_b <= std_logic_vector(to_unsigned(8432128, 32));
            wait for clk_period;
            assert (unsigned(sum) = to_unsigned(9086342,32)) report "TV 3: Failure" severity error;
            
            report "TV4";
            operand_a <= std_logic_vector(to_unsigned(984545, 32));
            operand_b <= std_logic_vector(to_unsigned(2164588, 32));
            wait for clk_period;
            assert (unsigned(sum) = to_unsigned(3149133,32)) report "TV 4: Failure" severity error;
            
            report "TV5";
            operand_a <= std_logic_vector(to_unsigned(2168321, 32));
            operand_b <= std_logic_vector(to_unsigned(6546321, 32));
            wait for clk_period;
            assert (unsigned(sum) = to_unsigned(8714642,32)) report "TV 5: Failure" severity error;
            
            report "TV6";
            operand_a <= std_logic_vector(to_unsigned(1564689132, 32));
            operand_b <= std_logic_vector(to_unsigned(513, 32));
            wait for clk_period;
            assert (unsigned(sum) = to_unsigned(1564689645,32)) report "TV 6: Failure" severity error;
            
            report "TV7";
            operand_a <= std_logic_vector(to_unsigned(64532118, 32));
            operand_b <= std_logic_vector(to_unsigned(65, 32));
            wait for clk_period;
            assert (unsigned(sum) = to_unsigned(64532183,32)) report "TV 7: Failure" severity error;
            
            report "TV8";
            operand_a <= std_logic_vector(to_unsigned(1824316, 32));
            operand_b <= std_logic_vector(to_unsigned(21638274, 32));
            wait for clk_period;
            assert (unsigned(sum) = to_unsigned(23462590,32)) report "TV 8: Failure" severity error;
            
            report "TV9";
            operand_a <= std_logic_vector(to_unsigned(54498631, 32));
            operand_b <= std_logic_vector(to_unsigned(651243123, 32));
            wait for clk_period;
            assert (unsigned(sum) = to_unsigned(705741754,32)) report "TV 9: Failure" severity error;
            
            report "TV10";
            operand_a <= std_logic_vector(to_unsigned(423645, 32));
            operand_b <= std_logic_vector(to_unsigned(63249842, 32));
            wait for clk_period;
            assert (unsigned(sum) = to_unsigned(63673487,32)) report "TV 10: Failure" severity error;
            wait;            
        
    end process testing;




end Behavioral;