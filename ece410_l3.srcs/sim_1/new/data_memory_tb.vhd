----------------------------------------------------------------------------------
-- Company: University of Alberta
-- Engineer: Matthew Chin (1799891), Kiyoshi Jim (1806660)
-- 
-- Create Date: 11/19/2026 01:04:42 PM
-- Design Name: Data Memory Testbench
-- Module Name: data_memory_tb - Behavioral
-- Project Name: ECE 410 - Lab 3: Part 1
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity data_memory_tb is
end data_memory_tb;

architecture Behavioral of data_memory_tb is

    signal clk_period   : time      := 10ns;
    signal clk          : std_logic := '0';
    
    signal address      : std_logic_vector(31 downto 0);
    signal write_data   : std_logic_vector(31 downto 0);
    signal data         : std_logic_vector(31 downto 0);
    signal write_en     : std_logic := '0';
    
    begin
        mem : entity work.data_mem(rtl) 
          port map (address => address, write_data => write_data,
                    data => data, write_en => write_en, clock => clk);
                    
        clk_process : process
            begin
                wait for clk_period/2;
                clk <= not(clk);
        end process clk_process;

        -- Addresses require 10 bits for 1024 addresses, binary to integer in architecture.
        -- 0b XXXX XXXX XXXX XXXX XXXX XX__ ____ ____
        -- Pre-loaded values at address 4, 8, 12.
        
        testing : process
            begin
                -- Confirm that all preloaded addresses have correct values.
                address <= x"92FE7C04";
                write_data <= x"F7F6F5F4"; -- This should not be the output.
                report "TV1 - Preloaded Data 1, Address 4 Test";
                wait for clk_period;
                assert (data = x"12345678") report "TV1 Failed" severity error;
                
                address <= x"123EBC08";
                report "TV2 - Preloaded Data 2, Address 8 Test";
                wait for clk_period;
                assert (data = x"DEADBEEF") report "TV2 Failed" severity error;
                
                address <= x"123EBC0D";
                report "TV3 - Preloaded Data 3, Address 12 Test";
                wait for clk_period;
                assert (data = x"11111111") report "TV3 Failed" severity error;
                
                -- Now test the writing capabilities.
                address <= x"8EB6AC14";
                write_data <= x"111FE111";
                write_en <= '1';
                report "TV4 - Writing Data, Address 20";
                wait for clk_period;
                assert (data = x"111FE111") report "TV4 Failed" severity error;
                
                address <= x"123EBC08";
                write_data <= x"222BD222";
                report "TV5 - Overwrite Memory, Address 8";
                wait for clk_period;
                assert (data = x"222BD222") report "TV5 Failed" severity error;
                
                -- Check non-initialized space
                address <= x"984CAC74";
                write_en <= '0';
                report "TV6 - Check Uninitialized, Address 116";
                wait for clk_period;
                assert (data = x"00000000") report "TV6 Failed" severity error;
                
                wait;
        end process testing;


end Behavioral;
