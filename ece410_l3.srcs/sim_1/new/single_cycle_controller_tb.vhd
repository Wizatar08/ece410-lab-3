----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/20/2026 10:06:40 AM
-- Design Name: 
-- Module Name: single_cycle_controller_tb - Behavioral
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

entity single_cycle_controller_tb is
--  Port ( );
end single_cycle_controller_tb;

architecture Behavioral of single_cycle_controller_tb is
    SIGNAL opcode              : STD_LOGIC_VECTOR(6 DOWNTO 0) := "0000000";
    SIGNAL funct3              : STD_LOGIC_VECTOR(2 DOWNTO 0) := "000";
    SIGNAL funct7              : STD_LOGIC := '0';
    SIGNAL zero_flag           : STD_LOGIC := '0';
    
    SIGNAL pc_select       : STD_LOGIC := '0';
    SIGNAL alu_select      : STD_LOGIC := '0';
    SIGNAL result_select   : STD_LOGIC := '0';
    SIGNAL mem_write       : STD_LOGIC := '0';
    SIGNAL reg_write       : STD_LOGIC := '0';
    SIGNAL tristate_enable : STD_LOGIC := '0';
    SIGNAL imm_sel         : STD_LOGIC_VECTOR(2 DOWNTO 0) := "000";
    SIGNAL alu_op          : STD_LOGIC_VECTOR(2 DOWNTO 0) := "000";
begin

    controller : entity work.controller(Behavioral)
        port map (
            opcode => opcode, funct3 => funct3, funct7 => funct7, zero_flag => zero_flag, pc_select => pc_select, alu_select => alu_select,
            result_select => result_select, mem_write => mem_write, reg_write => reg_write, tristate_enable => tristate_enable, imm_sel => imm_sel,
            alu_op => alu_op
        );

    process begin
        -- Adding
        report "Send add instruction to controller";
        opcode <= "0110011";
        funct3 <= "000";
        funct7 <= '0';
        zero_flag <= '0';
        
        wait for 5ns;
        
        assert pc_select = '0' report "Add instruction: pc_select should be 0" severity error;
        assert alu_select = '0' report "Add instruction: alu_select should be 0" severity error;
        assert result_select = '0' report "Add instruction: result_select should be 0" severity error;
        assert mem_write = '0' report "Add instruction: mem_write should be 0" severity error;
        assert reg_write = '1' report "Add instruction: reg_write should be 1" severity error;
        assert tristate_enable = '1' report "Add instruction: tristate_enable should be 1" severity error;
        assert imm_sel = "011" report "Add instruction: imm_sel should be 011" severity error;
        assert alu_op = "100" report "Add instruction: alu_op should be 100" severity error;
        
        wait for 5ns;
        
        -- Branch instruction - no branching
        report "Send branch instruction with no branching to controller";
        opcode <= "1100011";
        funct3 <= "000";
        funct7 <= '0';
        zero_flag <= '0';
        
        wait for 5ns;
        
        assert pc_select = '0' report "Branch instruction (no branch): pc_select should be 0" severity error;
        assert alu_select = '0' report "Branch instruction (no branch): alu_select should be 0" severity error;
        assert result_select = '0' report "Branch instruction (no branch): result_select should be 0" severity error;
        assert mem_write = '0' report "Branch instruction (no branch): mem_write should be 0" severity error;
        assert reg_write = '0' report "Branch instruction (no branch): reg_write should be 0" severity error;
        assert tristate_enable = '1' report "Branch instruction (no branch): tristate_enable should be 1" severity error;
        assert imm_sel = "101" report "Branch instruction (no branch): imm_sel should be 101" severity error;
        assert alu_op = "101" report "Branch instruction (no branch): alu_op should be 101" severity error;
        
        wait for 5ns;
        
        -- Branch instruction - with branching
        report "Send branch instruction with branching to controller";
        opcode <= "1100011";
        funct3 <= "000";
        funct7 <= '0';
        zero_flag <= '1';
        
        wait for 5ns;
        
        assert pc_select = '1' report "Branch instruction (take branch): pc_select should be 0" severity error;
        assert alu_select = '0' report "Branch instruction (take branch): alu_select should be 0" severity error;
        assert result_select = '0' report "Branch instruction (take branch): result_select should be 0" severity error;
        assert mem_write = '0' report "Branch instruction (take branch): mem_write should be 0" severity error;
        assert reg_write = '0' report "Branch instruction (take branch): reg_write should be 0" severity error;
        assert tristate_enable = '1' report "Branch instruction (take branch): tristate_enable should be 1" severity error;
        assert imm_sel = "101" report "Branch instruction (take branch): imm_sel should be 101" severity error;
        assert alu_op = "101" report "Branch instruction (take branch): alu_op should be 101" severity error;
        
        wait for 5ns;
        
        -- Load word instruction
        report "Send load word instruction to controller";
        opcode <= "0000011";
        funct3 <= "000";
        funct7 <= '0';
        zero_flag <= '0';
        
        wait for 5ns;
        
        assert pc_select = '0' report "Load word: pc_select should be 0" severity error;
        assert alu_select = '1' report "Load word: alu_select should be 1" severity error;
        assert result_select = '1' report "Load word: result_select should be 1" severity error;
        assert mem_write = '0' report "Load word: mem_write should be 0" severity error;
        assert reg_write = '1' report "Load word: reg_write should be 1" severity error;
        assert tristate_enable = '1' report "Load word: tristate_enable should be 1" severity error;
        assert imm_sel = "010" report "Load word: imm_sel should be 010" severity error;
        assert alu_op = "100" report "Load word: alu_op should be 100" severity error;
        
        wait for 5ns;
        
        -- Store word instruction
        report "Send store word instruction to controller";
        opcode <= "0100011";
        funct3 <= "010";
        funct7 <= '0';
        zero_flag <= '0';
        
        wait for 5ns;
        
        assert pc_select = '0' report "Store word: pc_select should be 0" severity error;
        assert alu_select = '1' report "Store word: alu_select should be 1" severity error;
        assert result_select = '1' report "Store word: result_select should be 1" severity error;
        assert mem_write = '1' report "Store word: mem_write should be 1" severity error;
        assert reg_write = '0' report "Store word: reg_write should be 0" severity error;
        assert tristate_enable = '1' report "Store word: tristate_enable should be 1" severity error;
        assert imm_sel = "100" report "Store word: imm_sel should be 100" severity error;
        assert alu_op = "100" report "Store word: alu_op should be 100" severity error;
        
        wait for 5ns;
        
        -- NOP word instruction
        report "Send NOP (garbage) word instruction to controller";
        opcode <= "1111000";
        funct3 <= "001";
        funct7 <= '1';
        zero_flag <= '0';
        
        wait for 5ns;
        
        assert pc_select = '0' report "NOP: pc_select should be 0" severity error;
        assert alu_select = '0' report "NOP: alu_select should be 0" severity error;
        assert result_select = '0' report "NOP: result_select should be 0" severity error;
        assert mem_write = '0' report "NOP: mem_write should be 0" severity error;
        assert reg_write = '0' report "NOP: reg_write should be 0" severity error;
        assert tristate_enable = '1' report "NOP: tristate_enable should be 1" severity error;
        assert imm_sel = "000" report "NOP: imm_sel should be 000" severity error;
        assert alu_op = "000" report "NOP: alu_op should be 000" severity error;
        
        wait;
        
    end process;

end Behavioral;
