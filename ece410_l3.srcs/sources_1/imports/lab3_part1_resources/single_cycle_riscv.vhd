------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : single_cycle_riscv.vhdl
-- Authors     : Antonio Alejandro Andara Lara
-- Date        : 23-Oct-2025
------------------------------------------------------------------------
-- Description  : Top-level RISC-V CPU combining single-cycle datapath and control logic.
--                Executes basic load, store, and arithmetic instructions.
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY single_cycle_riscv IS
    PORT (
        clock     : IN STD_LOGIC;
        out_data : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    );
END ENTITY;

ARCHITECTURE Structural OF single_cycle_riscv IS
    SIGNAL zero_flag                        : STD_LOGIC                     := '0';
    SIGNAL pc, pc_next                      : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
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
    -- BEGIN MODIFIED:
    SIGNAL tristate_enable                  : STD_LOGIC;
    SIGNAL pc_select                        : STD_LOGIC;
    -- END MODIFIED

BEGIN

    datapath : ENTITY work.lw_sw_datapath(structural)
        PORT MAP(
            -- TODO: complete datapath port connections
            clock           => clock,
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
            out_data    => out_data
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
END ARCHITECTURE Structural;
