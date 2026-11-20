----------------------------------------------------------------------------------
-- Company: University Of Alberta
-- Engineer: Matthew Chin (1799891), Kiyoshi Jim (1806660)
-- 
-- Create Date: 11/05/2026 09:29:21 PM
-- Design Name:  Register File Module Testbench
-- Module Name: - register_file_tb Behavioral
-- Project Name: ECE 410 Lab 3 - Part 1
----------------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY register_file_tb IS
END ENTITY;

architecture Behavioral of register_file_tb is
    signal clk_period : time := 10 ns;
    signal clock : STD_LOGIC := '0';
    signal rs1_addr : STD_LOGIC_VECTOR(4 DOWNTO 0) := "00000";
    signal rs2_addr : STD_LOGIC_VECTOR(4 DOWNTO 0) := "00000";
    signal rd_addr : STD_LOGIC_VECTOR(4 DOWNTO 0) := "00000";
    signal rd_data : STD_LOGIC_VECTOR(31 DOWNTO 0) := x"00000000";
    signal rs1_data : STD_LOGIC_VECTOR(31 DOWNTO 0) := x"00000000";
    signal rs2_data : STD_LOGIC_VECTOR(31 DOWNTO 0) := x"00000000";
    signal rd_we : STD_LOGIC := '0';
begin

    register_file : entity work.register_file(behavioral)
        port map (
            clock => clock, rs1_addr => rs1_addr, rs2_addr => rs2_addr, rd_addr => rd_addr,
            rd_data => rd_data, rs1_data => rs1_data, rs2_data => rs2_data, rd_we => rd_we
        );
        
    process begin
        clock <= not(clock);
        wait for clk_period/2;
    end process;
    
    process begin
        wait for clk_period/4;
        
        rs1_addr <= "00100";
        rd_addr <= "00111";
        rd_data <= x"6963BB7A";
        
        assert rs1_data = x"00000000"
        report "Get RS1 data failed"
        severity error;
        
        wait for clk_period;
        
        rs2_addr <= "00111";
        assert rs2_data = x"00000000"
        report "rd_we is 0 but rd data is still being read"
        severity error;
        
        rd_we <= '1';
        
        wait for clk_period;
        
        rd_addr <= "01000";
        rd_data <= x"555543BC";
        rs1_addr <= "01000";
        
        assert rs2_data = x"6963BB7A"
        report "rd_we is 1 but rd data is not updating on clk cycle"
        severity error;
        
        assert rs1_data = x"00000000"
        report "Data that should be loaded to register 01000 has not reached clk cycle so output should remain the same as before"
        severity error;
        
        wait for clk_period;
        
        assert rs1_data = x"555543BC"
        report "Data not loading into register file"
        severity error;
        
        wait for clk_period;
        
        assert rs1_data = x"00000000"
        report "Output rs2_data should change on address change"
        severity error;
        
        rs2_addr <= "10011";
        
        wait;
    end process;

end Behavioral;