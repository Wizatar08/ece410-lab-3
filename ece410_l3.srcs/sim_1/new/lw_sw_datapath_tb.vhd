----------------------------------------------------------------------------------
-- Company: University of Alberta
-- Engineer: Matthew Chin (1799891), Kiyoshi Jim (1806660)
-- 
-- Create Date: 11/20/2026 10:09:36 AM
-- Design Name: Datapath Testbench
-- Module Name: lw_sw_datapath_tb - Behavioral
-- Project Name: ECE 410 - Lab 3: Part 1
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity lw_sw_datapath_tb is
end lw_sw_datapath_tb;

architecture Behavioral of lw_sw_datapath_tb is
    
    -- Clock Signals
    signal clk_period   : time := 10ns;
    signal clk          : std_logic := '1'; 
    
    
    -- Datapath Signals (Input Signals)
     signal mem_write       : STD_LOGIC := '0';
     signal reg_write       : STD_LOGIC := '0';
     signal alu_select      : STD_LOGIC := '0';
     signal result_select   : STD_LOGIC := '0';
     signal tristate_enable : STD_LOGIC := '1';
     signal imm_sel         : STD_LOGIC_VECTOR(2 DOWNTO 0) := (OTHERS => '0');
     signal alu_op          : STD_LOGIC_VECTOR(2 DOWNTO 0) := (OTHERS => '0');
     signal pc_select       : STD_LOGIC; -- Modified, 0 if continue with sequencial PC or 1 for branching PC
    
    -- Datapath Signals (Output Signals)    
     signal opcode          : STD_LOGIC_VECTOR(6 DOWNTO 0) := (OTHERS => '0');
     signal funct3          : STD_LOGIC_VECTOR(2 DOWNTO 0) := (OTHERS => '0');
     signal funct7          : STD_LOGIC := '0';
     signal zero_flag       : STD_LOGIC := '0';
     signal out_data        : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
     
     -- Control signals per instruction
--    SIGNAL controls     : STD_LOGIC_VECTOR(9 DOWNTO 0);
    CONSTANT CTRL_LW  : STD_LOGIC_VECTOR(9 DOWNTO 0) := "1110010100";
    CONSTANT CTRL_SW  : STD_LOGIC_VECTOR(9 DOWNTO 0) := "1101100100";
    CONSTANT CTRL_ADD : STD_LOGIC_VECTOR(9 DOWNTO 0) := "0010011100";
    CONSTANT CTRL_NOP : STD_LOGIC_VECTOR(9 DOWNTO 0) := "0000000000";
    CONSTANT CTRL_BEQ : STD_LOGIC_VECTOR(9 DOWNTO 0) := "0000101101";

begin

    dp : entity work.lw_sw_datapath(structural)
         port map (
            clock           => clk,
            tristate_enable => tristate_enable, 
            
            mem_write       => mem_write,
            reg_write       => reg_write,
            alu_select      => alu_select,
            result_select   => result_select,
            imm_sel         => imm_sel,
            alu_op          => alu_op,
            
            pc_select       => pc_select,
            
            opcode          => opcode,
            funct3          => funct3,
            funct7          => funct7,
            zero_flag       => zero_flag,
            out_data        => out_data
         );


    clk_process : process 
    begin
        clk <= not(clk);
        wait for clk_period/2;
    end process clk_process;
    
    testing : process
        variable controls : STD_LOGIC_VECTOR(9 downto 0);
    begin
        
        
        -- lw x11, 4(x10)       [Register 11 updated to 0x12345678 and is outputted]
        report "Instruction 1 Datapath - lw x11, 4(x10)";
        controls := CTRL_LW;
        alu_select <= controls(9);
        result_select <= controls(8);
        reg_write <= controls(7);
        mem_write <= controls(6);
        imm_sel  <= controls(5 DOWNTO 3);
        alu_op <= controls(2 DOWNTO 0);
        pc_select <= '0';
        
        wait for 2ns;
        assert (opcode = "0000011")     report "Instruction 1 - LW, opcode should be 0000011" severity error;
        assert (funct3 = "010")         report "Instruction 1 - LW, funct3 should be 010" severity error;
        -- funct7 can be anything
        assert (zero_flag = '0')        report "Instruction 1 - LW, zero flag should be 0" severity error;
        assert (out_data = x"12345678") report "Instruction 1 - LW, out_data should be 0x12345678" severity error;
        
        wait for clk_period - 2ns;
        -- sw x11, 8(x10)
        report "Instruction 2 Datapath - sw x11, 8(x10)";
        controls := CTRL_SW;
        alu_select <= controls(9);
        result_select <= controls(8);
        reg_write <= controls(7);
        mem_write <= controls(6);
        imm_sel  <= controls(5 DOWNTO 3);
        alu_op <= controls(2 DOWNTO 0);
        pc_select <= '0';
        
        wait for 2ns;
        assert (opcode = "0100011")     report "Instruction 2 - SW, opcode should be 0100011" severity error;
        assert (funct3 = "010")         report "Instruction 2 - SW, funct3 should be 010" severity error;
        -- funct7 can be anything
        assert (zero_flag = '0')        report "Instruction 2 - SW, zero flag should be 0" severity error;
        assert (out_data = x"DEADBEEF") report "Instruction 2 - SW, out_data should be 0xDEADBEEF" severity error;
        
        wait for clk_period - 2ns;
        -- lw x12, 12(x0)
        report "Instruction 3 Datapath - lw x12, 12(x0)";
        controls := CTRL_LW;
        alu_select <= controls(9);
        result_select <= controls(8);
        reg_write <= controls(7);
        mem_write <= controls(6);
        imm_sel  <= controls(5 DOWNTO 3);
        alu_op <= controls(2 DOWNTO 0);
        pc_select <= '0';
        
        wait for 2ns;
        assert (opcode = "0000011")     report "Instruction 3 - LW, opcode should be 0000011" severity error;
        assert (funct3 = "010")         report "Instruction 3 - LW, funct3 should be 010" severity error;
        -- funct7 can be anything
        assert (zero_flag = '0')        report "Instruction 3 - LW, zero flag should be 0" severity error;
        assert (out_data = x"11111111") report "Instruction 3 - LW, out_data should be 0x11111111" severity error;
        
        wait for clk_period - 2ns;
        -- add x13, x12, x11
        report "Instruction 4 Datapath - add x13, x12, x11";
        controls := CTRL_ADD;
        alu_select <= controls(9);
        result_select <= controls(8);
        reg_write <= controls(7);
        mem_write <= controls(6);
        imm_sel  <= controls(5 DOWNTO 3);
        alu_op <= controls(2 DOWNTO 0);
        pc_select <= '0';
        
        wait for 2ns;
        assert (opcode = "0110011")     report "Instruction 4 - ADD, opcode should be 0110011" severity error;
        assert (funct3 = "000")         report "Instruction 4 - ADD, funct3 should be 000" severity error;
        assert (funct7 = '0')           report "Instruction 4 - ADD, funct3 should be 0" severity error;
        assert (zero_flag = '0')        report "Instruction 4 - ADD, zero flag should be 0" severity error;
        assert (out_data = x"23456789") report "Instruction 4 - ADD, out_data should be 0x23456789" severity error;
        
        wait for clk_period - 2ns;
        -- beq x13, x11, 8
        report "Instruction 5 Datapath - beq x13, x11, 8";
        controls := CTRL_BEQ;
        alu_select <= controls(9);
        result_select <= controls(8);
        reg_write <= controls(7);
        mem_write <= controls(6);
        imm_sel  <= controls(5 DOWNTO 3);
        alu_op <= controls(2 DOWNTO 0);
        pc_select <= '0';
        
        wait for 2ns;
        assert (opcode = "1100011")     report "Instruction 5 - BEQ, opcode should be 1100011" severity error;
        assert (funct3 = "000")         report "Instruction 5 - BEQ, funct3 should be 000" severity error;
        -- funct7 can be anything
        assert (zero_flag = '0')        report "Instruction 5 - BEQ, zero flag should be 0" severity error;
        assert (out_data = x"11111111") report "Instruction 5 - BEQ, out_data should be 0x11111111" severity error;
        
        wait for clk_period - 2ns;
        -- beq x10, x10, 8
        report "Instruction 6 Datapath - beq x10, x10, 8";
        controls := CTRL_BEQ;
        alu_select <= controls(9);
        result_select <= controls(8);
        reg_write <= controls(7);
        mem_write <= controls(6);
        imm_sel  <= controls(5 DOWNTO 3);
        alu_op <= controls(2 DOWNTO 0);
        pc_select <= '0';
        
        wait for 2ns;
        assert (opcode = "1100011")     report "Instruction 6 - BEQ, opcode should be 1100011" severity error;
        assert (funct3 = "000")         report "Instruction 6 - BEQ, funct3 should be 000" severity error;
        -- funct7 can be anything
        assert (zero_flag = '1')        report "Instruction 6 - BEQ, zero flag should be 1" severity error;
        assert (out_data = x"00000000") report "Instruction 6 - BEQ, out_data should be 0x00000000" severity error;
        
        wait for clk_period - 2ns;
        -- NOP Instruction
        report "Instruction 7 Datapath - NOP";
        controls := CTRL_NOP;
        alu_select <= controls(9);
        result_select <= controls(8);
        reg_write <= controls(7);
        mem_write <= controls(6);
        imm_sel  <= controls(5 DOWNTO 3);
        alu_op <= controls(2 DOWNTO 0);
        pc_select <= '0';
        
        wait for 2ns;
        assert (opcode = "0110011")      report "Instruction 7 - NOP, opcode should not be any valid opcode" severity error;
        -- Dont care about anything else, the opcode for the next insturction in the instruction mem is
        -- technically add but we say its an NOP instruction, but will still update to the add instruction
        -- opcode since the PC is incremented
        wait;
    end process testing;



end Behavioral;
