------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : single_cycle_controller.vhdl
-- Authors     : Antonio Alejandro Andara Lara
-- Date        : 23-Oct-2025
------------------------------------------------------------------------
-- Description  : Single-cycle control unit for a simple RISC-V processor.
--                Decodes opcode, funct3, and funct7 fields to generate
--                ALU, memory, and register control signals.
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY controller IS
    PORT (
        opcode              : IN STD_LOGIC_VECTOR(6 DOWNTO 0);
        funct3              : IN STD_LOGIC_VECTOR(2 DOWNTO 0);
        funct7              : IN STD_LOGIC;
        zero_flag           : IN STD_LOGIC;
        
        pc_select       : OUT STD_LOGIC;
        alu_select      : OUT STD_LOGIC;
        result_select   : OUT STD_LOGIC;
        mem_write       : OUT STD_LOGIC;
        reg_write       : OUT STD_LOGIC;
        tristate_enable : OUT STD_LOGIC;
        imm_sel         : OUT STD_LOGIC_VECTOR(2 DOWNTO 0);
        alu_op          : OUT STD_LOGIC_VECTOR(2 DOWNTO 0)
    );
END controller;

ARCHITECTURE Behavioral OF controller IS
    -- "controls" is a compact control word encoding all the main control signals.
    -- Bit mapping (from MSB to LSB):
    --   [9]   - Selects ALU B operand source (0 = register, 1 = immediate) (ALU TO DATA MEMORY)
    --   [8]   - Selects write-back data source (0 = ALU result, 1 = memory read)
    --   [7]   - Enables register file write
    --   [6]   - Enables data memory write
    --   [5:3] - Selects immediate format depending on the instruction type (I, S, etc.)
    --   [2:0] - ALU control operation code
    --
    -- Each instruction assigns a 10-bit pattern to "controls" that defines its full
    -- control behavior in a single line using the WITH-SELECT statement below.
    SIGNAL controls     : STD_LOGIC_VECTOR(9 DOWNTO 0);

    -- added for visibility in simulation
    TYPE instruction IS (LW, SW, ADD, BEQ, NOP);
    SIGNAL instr : instruction := NOP;
    SIGNAL aux          : STD_LOGIC_VECTOR(10 DOWNTO 0);

    -- Instruction opcodes. add new values for each instruction
    CONSTANT OPCODE_LW      : STD_LOGIC_VECTOR(6 DOWNTO 0)  := "0000011";
    CONSTANT OPCODE_SW      : STD_LOGIC_VECTOR(6 DOWNTO 0)  := "0100011";
    CONSTANT OPCODE_ADD     : STD_LOGIC_VECTOR(6 DOWNTO 0)  := "0110011";
    -- BGEIN MODIFIED:
    CONSTANT OPCODE_BRANCH  : STD_LOGIC_VECTOR(6 DOWNTO 0)  := "1100011";
    -- END MODIFIED

    -- Control signals per instruction
    CONSTANT CTRL_LW  : STD_LOGIC_VECTOR(9 DOWNTO 0) := "1110010100";
    CONSTANT CTRL_SW  : STD_LOGIC_VECTOR(9 DOWNTO 0) := "1101100100";
    CONSTANT CTRL_ADD : STD_LOGIC_VECTOR(9 DOWNTO 0) := "0010011100";
    CONSTANT CTRL_NOP : STD_LOGIC_VECTOR(9 DOWNTO 0) := "0000000000";
    -- BEGIN MODIFIED:
    CONSTANT CTRL_BEQ : STD_LOGIC_VECTOR(9 DOWNTO 0) := "0000101101";
    -- CTRL BEQ Description
    -- [9] Not using ALU going into Data Memory so set to '0'
    -- [8] Need to use ALU select to update PC so set to '0'
    -- [7] Were writing to the PC register so enable write with '0'
    -- [6] Were not using memory so dont enable with '0'
    -- [5:3] Were using a B type so "101" (See ext_unit architecture)
    -- [2:0] The ALU should be adding the PC to the immediate so "101"
    
    
    -- END MODIFIED

BEGIN
    tristate_enable <= '1';
    aux <= funct7 & funct3 & opcode;

    decode : PROCESS (opcode, funct3, funct7, zero_flag)
    BEGIN
        controls <= CTRL_NOP; -- default assignment
        pc_select <= '0';     -- Default, dont branch.

        CASE opcode IS
            WHEN OPCODE_LW =>
                instr <= LW;
                controls <= CTRL_LW;
            WHEN OPCODE_SW =>
                instr <= SW;
                controls <= CTRL_SW;
            WHEN OPCODE_ADD =>
                IF funct3 = "000" AND funct7 = '0' THEN
                    instr <= ADD;
                    controls <= CTRL_ADD;
                END IF;
            -- BEGIN MODIFIED:
            WHEN OPCODE_BRANCH => 
                
                CASE funct3 IS
                
                    -- BEQ Instruction
                    WHEN "000" =>
                        instr <= BEQ;           -- Update Instruction Type
                        controls <= CTRL_BEQ;   -- Update all controller inputs using predetermined
                        
                        -- Zero flag is immediately updated from controller outputs, combinational logic
                        -- If the zero flag is raised then we know the rs1 and rs2 data is equal so we branch
                        pc_select <= zero_flag;
                    
                    -- BNE Instruction
                    WHEN "001" =>
                    
                    -- BLT Instruction
                    WHEN "100" =>
                    
                    -- BGE Instruction
                    WHEN "101" =>
                    
                    -- BLTU Instruction
                    WHEN "110" =>
                    
                    -- BGEU Instruction
                    WHEN "111" =>
                    
                    
                    
                    WHEN OTHERS =>
                    
                END CASE;
            
            -- END MODIFIED
                
            WHEN OTHERS =>
                instr <= NOP;
                controls <= CTRL_NOP;
        END CASE;
    END PROCESS;

    -- controller output assignments
    alu_select <= controls(9);
    result_select <= controls(8);
    reg_write <= controls(7);
    mem_write <= controls(6);
    imm_sel  <= controls(5 DOWNTO 3);
    alu_op <= controls(2 DOWNTO 0);

END Behavioral;
