------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : single_cycle_datapath.vhdl
-- Authors     : Antonio Alejandro Andara Lara
-- Date        : 23-Oct-2025
------------------------------------------------------------------------
-- Description  : Structural implementation of a single-cycle RISC-V datapath.
--                Includes PC, instruction fetch, decode, ALU, memory, and write-back.
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY lw_sw_datapath IS
    PORT (
        clock           : IN STD_LOGIC;
        mem_write       : IN STD_LOGIC;
        reg_write       : IN STD_LOGIC;
        alu_select      : IN STD_LOGIC;
        result_select   : IN STD_LOGIC;
        tristate_enable : IN STD_LOGIC;
        imm_sel         : IN STD_LOGIC_VECTOR(2 DOWNTO 0);
        alu_op          : IN STD_LOGIC_VECTOR(2 DOWNTO 0);
        pc_select       : IN STD_LOGIC; -- Modified, 0 if continue with sequencial PC or 1 for branching PC
        
        opcode          : OUT STD_LOGIC_VECTOR(6 DOWNTO 0);
        funct3          : OUT STD_LOGIC_VECTOR(2 DOWNTO 0);
        funct7          : OUT STD_LOGIC;
        zero_flag       : OUT STD_LOGIC;
        out_data        : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        
        -- MODIFIED
        pc_out, pc_next_out, pc_p4_out, pc_branch_out       : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        instruction_out, imm_ext_out, alu_result_out    : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        rs1_data_out, rs2_data_out, rd_data_out         : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
        
    );
END ENTITY;

ARCHITECTURE structural OF lw_sw_datapath IS

    SIGNAL pc, pc_next, pc_p4, pc_branch        : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL instruction, imm_ext, alu_result     : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL rs1_data, rs2_data, rd_data          : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL result_mux_o                         : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL alu_mux_o                            : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');

BEGIN
    opcode   <= instruction(6 DOWNTO 0);
    funct3   <= instruction(14 DOWNTO 12);
    funct7   <= instruction(30);
    
    pc_out          <= pc;
    pc_next_out     <= pc_next;
    pc_p4_out       <= pc_p4;
    pc_branch_out   <= pc_branch;
    instruction_out <= instruction;
    imm_ext_out     <= imm_ext;
    alu_result_out  <= alu_result;
    rs1_data_out    <= rs1_data;
    rs2_data_out    <= rs2_data;
    rd_data_out     <= rd_data;
------------------------------------------------------------------------
-- FETCH BLOCK
------------------------------------------------------------------------
    dp_pc_adder : ENTITY work.adder_32(Behavioral)
        PORT MAP(
            op_a => pc,
            op_b => x"00000004",
            sum  => pc_p4
        );
    
    dp_pc : ENTITY work.program_counter(Behavioral)
        PORT MAP(
            clock   => clock,
            pc_out  => pc,
            pc_next => pc_next
        );

    dp_instr_mem : ENTITY work.instr_mem(rtl)
        PORT MAP(
            address => pc,
            data    => instruction
        );

    -- MODIFIED
    
    dp_pc_branch : ENTITY work.adder_32(Behavioral)
        PORT MAP (
            op_a    => pc,
            op_b    => imm_ext,
            sum     => pc_branch
        );
        
    dp_pc_select : ENTITY work.mux_2to1(behavioral)
        PORT MAP(
            in0     => pc_p4,       -- Branch not taken, PC + 4
            in1     => pc_branch,   -- Branch taken
            out_y   => pc_next,
            sel     => pc_select
        );
    -- END OF MODIFIED

------------------------------------------------------------------------
-- DECODE BLOCK
------------------------------------------------------------------------
    dp_regfile : ENTITY work.register_file(behavioral)
        PORT MAP(
            clock    => clock,
            rs1_addr => instruction(19 downto 15),
            rs2_addr => instruction(24 downto 20),
            rd_addr  => instruction(11 downto 7),
            rd_data  => result_mux_o,
            rs1_data => rs1_data,
            rs2_data => rs2_data,
            rd_we    => reg_write
        );

    -- TODO: Instantiate your immediate extension unit here.
    --       Connect it to the <dp_7> 'instruction[31:7]' input,
    --       the imm_sel 'imm_sel' control signal, and drive
    --       the <dp_9> 'imm_ext' output.
    
    
    dp_ext_unit : ENTITY work.ext_unit(Behavioral)
        PORT MAP (
            instr   => instruction(31 downto 7),
            imm_sel => imm_sel,
            imm_ext => imm_ext
        );

------------------------------------------------------------------------
-- EXECUTE & MEMORY BLOCK
------------------------------------------------------------------------
    dp_alu_select : ENTITY work.mux_2to1(behavioral)
        PORT MAP(
            in0   => rs2_data,
            in1   => imm_ext,
            out_y => alu_mux_o,
            sel   => alu_select
        );

    dp_alu : ENTITY work.alu(behavioral)
        PORT MAP(
            src_a     => rs1_data,
            src_b     => alu_mux_o,
            alu_ctrl  => alu_op,
            result    => alu_result,
            zero_flag => zero_flag
        );

    dp_data_mem : ENTITY work.data_mem(rtl)
        PORT MAP(
            clock      => clock,
            address    => alu_result,
            write_data => rs2_data,
            data       => rd_data,
            write_en   => mem_write
        );

------------------------------------------------------------------------
-- WRITE-BACK BLOCK
------------------------------------------------------------------------
    dp_result_src : ENTITY work.mux_2to1(behavioral)
        PORT MAP(
            in0   => alu_result,
            in1   => rd_data,
            out_y => result_mux_o,
            sel   => result_select
        );

    dp_tri_state_buffer: ENTITY work.tri_state_buffer(Behavioral)
        PORT MAP(
            output_en       => tristate_enable,
            buffer_input    => result_mux_o,
            buffer_output   => out_data
        );

END structural;
