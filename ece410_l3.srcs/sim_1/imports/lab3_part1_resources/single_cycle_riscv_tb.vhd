----------------------------------------------------------------------------------
-- Company: University Of Alberta
-- Engineer: Matthew Chin (1799891), Kiyoshi Jim (1806660)
-- 
-- Create Date: 11/20/2026 09:29:21 PM
-- Design Name:  Single Cycle RISC-V Testbench
-- Module Name: - single_cycle_riscv_tb Behavioral
-- Project Name: ECE 410 Lab 3 - Part 1
----------------------------------------------------------------------------------


LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY single_cycle_riscv_tb IS
END ENTITY;

ARCHITECTURE Behavioral OF single_cycle_riscv_tb IS
    -- Clock Signals
    signal clk_period   : time := 10ns;
    signal clk          : std_logic := '0'; 
    
    SIGNAL zero_flag                        : STD_LOGIC                     := '0';
    SIGNAL pc, pc_next, pc_p4, pc_branch   : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL instruction, imm_ext, alu_result : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL rs1_data, rs2_data, rd_data      : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL mem_write                        : STD_LOGIC;
    SIGNAL reg_write                        : STD_LOGIC;
    SIGNAL funct7                           : STD_LOGIC;
    SIGNAL alu_select, result_select        : STD_LOGIC;
    SIGNAL funct3                           : STD_LOGIC_VECTOR(2 DOWNTO 0);
    SIGNAL imm_sel                          : STD_LOGIC_VECTOR(2 DOWNTO 0);
    SIGNAL alu_op                           : STD_LOGIC_VECTOR(2 DOWNTO 0);
    SIGNAL opcode                           : STD_LOGIC_VECTOR(6 DOWNTO 0);
    SIGNAL tristate_enable                  : STD_LOGIC;
    SIGNAL pc_select                        : STD_LOGIC;
    SIGNAL out_data                         : STD_LOGIC_VECTOR(31 downto 0) := (OTHERS => '0');

BEGIN

    datapath : ENTITY work.lw_sw_datapath(structural)
        PORT MAP(
            -- TODO: complete datapath port connections
            clock           => clk,
            mem_write       => mem_write,
            reg_write       => reg_write,
            alu_select      => alu_select,
            result_select   => result_select,
            tristate_enable => tristate_enable,
            imm_sel         => imm_sel,
            alu_op          => alu_op,
            pc_select       => pc_select,
            
            opcode      => opcode,
            funct3      => funct3,
            funct7      => funct7,
            zero_flag   => zero_flag,
            out_data    => out_data,
            
            pc_out => pc,
            pc_next_out => pc_next,
            pc_p4_out => pc_p4,
            pc_branch_out => pc_branch,
            instruction_out => instruction,
            imm_ext_out => imm_ext,
            alu_result_out => alu_result,
            rs1_data_out => rs1_data,
            rs2_data_out => rs2_data,
            rd_data_out => rd_data
        );

    control_unit : ENTITY work.controller(behavioral)
        PORT MAP(
            -- TODO: complete controller port connections
            zero_flag   => zero_flag,
            opcode      => opcode,
            funct3      => funct3,
            funct7      => funct7,
            
            pc_select       => pc_select,
            alu_select      => alu_select,
            result_select   => result_select,
            mem_write       => mem_write,
            reg_write       => reg_write,
            tristate_enable => tristate_enable,
            imm_sel         => imm_sel,
            alu_op          => alu_op
            -- End of modified
        );
        
    clk_process : process 
    begin
        wait for clk_period/2;
        clk <= not(clk);
        
    end process clk_process;
    
    testing: PROCESS
    BEGIN
        wait for 1ns;
    
        report "TV1 - lw x11, 4(x10)";
        assert (out_data = x"12345678") report "TV1 Failed" severity error;
        wait for clk_period;
        
        report "TV2 - sw x11, 8(x10)";
        assert (out_data = x"DEADBEEF") report "TV2 Failed" severity error;
        wait for clk_period;
        
        report "TV3 - lw x12, 12(x0)";
        assert (out_data = x"11111111") report "TV3 Failed" severity error;
        wait for clk_period;
        
        report "TV4 - add x13, x12, x11";
        assert (out_data = x"23456789") report "TV4 Failed" severity error;
        wait for clk_period;
        
        report "TV5 - beq x13, x11, 8";
        assert (out_data = x"11111111") report "TV5 Failed" severity error;
        wait for clk_period;
        
        report "TV6 - beq x10, x10, 8";
        assert (out_data = x"00000000") report "TV6 Failed" severity error;
        wait for clk_period;
        
        -- TV7 Skipped, Instruction Skipped
        
        report "TV8 - add x11, x13, x12";
        assert (out_data = x"3456789A") report "TV8 Failed" severity error;
        
        wait;
    
    END PROCESS;
END ARCHITECTURE Behavioral;