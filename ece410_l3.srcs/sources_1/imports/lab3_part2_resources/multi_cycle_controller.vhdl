------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : multi_cycle_controller.vhdl
-- Authors     : Antonio Alejandro Andara Lara
-- Date        : 23-Oct-2025
------------------------------------------------------------------------
-- Description  : RISC-V Multi-Cycle Controller
-- Two-process FSM implementation with current_state and next_state.
-- Controls sequencing of datapath operations across FETCH, DECODE, MEMORY, etc.
-- Generates control signals for ALU, memory, register file, and immediate logic.
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;
USE work.multi_cycle_pkg.ALL;

ENTITY multi_cycle_controller IS
    PORT (
        clock       : IN  STD_LOGIC;
        reset       : IN  STD_LOGIC;
        op_code     : IN  STD_LOGIC_VECTOR(6 DOWNTO 0);
        funct3      : IN  STD_LOGIC_VECTOR(2 DOWNTO 0);
        funct7_bit5 : IN  STD_LOGIC;
        zero_flag   : IN  STD_LOGIC;
        output_en   : OUT STD_LOGIC;
        adr_src     : OUT STD_LOGIC;
        pc_write    : OUT STD_LOGIC;
        ir_write    : OUT STD_LOGIC;
        mem_write   : OUT STD_LOGIC;
        reg_write   : OUT STD_LOGIC;
        result_src  : OUT STD_LOGIC_VECTOR(1 DOWNTO 0);
        imm_sel     : OUT STD_LOGIC_VECTOR(2 DOWNTO 0);
        alu_src_a   : OUT STD_LOGIC_VECTOR(1 DOWNTO 0);
        alu_src_b   : OUT STD_LOGIC_VECTOR(1 DOWNTO 0);
        alu_ctrl    : OUT STD_LOGIC_VECTOR(2 DOWNTO 0);
        instr_code  : OUT instr
    );
END multi_cycle_controller;

ARCHITECTURE behavioral OF multi_cycle_controller IS

    --------------------------------------------------------------------------
    -- State and Instruction Type Definitions
    --------------------------------------------------------------------------
--    TYPE instr IS (LW, SW, ADD, SUB, BEQ, BNE, ADDI, SLLI, SRLI, XORR, NOP);
    TYPE instruction_type IS (U, J, I, S, B, R);
    TYPE state_type IS (
        RESET_INIT,
        FETCH,
        DECODE,
        MEM_ADR,
        MEM_READ,
        MEM_WB,
        ALU_WB,
        MEM_W,
        BRANCH,
        STOP_HALT
    );

    SIGNAL current_state, next_state : state_type := RESET_INIT;
    SIGNAL instr_type : instruction_type;    
    SIGNAL instruction : instr;

    --------------------------------------------------------------------------
    -- Opcode definitions
    --------------------------------------------------------------------------
    -- MODIFIED SECTION:
    CONSTANT OPCODE_LW      : STD_LOGIC_VECTOR(6 DOWNTO 0) := "0000011";
    CONSTANT OPCODE_SW      : STD_LOGIC_VECTOR(6 DOWNTO 0) := "0100011";
    CONSTANT OPCODE_RTYPE   : STD_LOGIC_VECTOR(6 DOWNTO 0) := "0110011";
    CONSTANT OPCODE_BRANCH  : STD_LOGIC_VECTOR(6 DOWNTO 0) := "1100011";
    CONSTANT OPCODE_IMM     : STD_LOGIC_VECTOR(6 DOWNTO 0) := "0010011";
    CONSTANT OPCODE_HALT    : STD_LOGIC_VECTOR(6 DOWNTO 0) := "1111111";
    
    -- WILL BE PERFORMING TEA (Tiny Encryption Algorithm) For PART 3, 
    -- For the assembly program use the add immediate to add the delta.
    -- The following instructions MUST BE IMPLEMENTED IN THE STATE MACHINE:
        -- ADDI
        -- SLLI
        -- SRLI
        -- SUB
        -- XOR
        -- BNE
    -- These additions also covers PART 2! (Add 3 different instructions not currently supported)

    -- END OF MODIFIED
    
    TYPE imm_codes IS ARRAY (instruction_type) OF STD_LOGIC_VECTOR(2 DOWNTO 0);
    CONSTANT imm_code : imm_codes := (
        U => "000",
        J => "001",
        I => "010",
        S => "011",
        B => "100",
        R => "111"
    );

    --------------------------------------------------------------------------
    -- Control signals
    --------------------------------------------------------------------------
    SIGNAL adr_src_s    : STD_LOGIC;
    SIGNAL pc_write_s   : STD_LOGIC;
    SIGNAL ir_write_s   : STD_LOGIC;
    SIGNAL mem_write_s  : STD_LOGIC;
    SIGNAL reg_write_s  : STD_LOGIC;
    SIGNAL result_src_s : STD_LOGIC_VECTOR(1 DOWNTO 0);
    SIGNAL imm_sel_s    : STD_LOGIC_VECTOR(2 DOWNTO 0);
    SIGNAL alu_src_a_s  : STD_LOGIC_VECTOR(1 DOWNTO 0);
    SIGNAL alu_src_b_s  : STD_LOGIC_VECTOR(1 DOWNTO 0);
    SIGNAL alu_ctrl_s   : STD_LOGIC_VECTOR(2 DOWNTO 0);

    SIGNAL aux : STD_LOGIC_VECTOR(10 DOWNTO 0); -- added for visibility

BEGIN

    --------------------------------------------------------------------------
    -- Control signal assignments to output ports
    --------------------------------------------------------------------------
    adr_src    <= adr_src_s;
    pc_write   <= pc_write_s;
    ir_write   <= ir_write_s;
    mem_write  <= mem_write_s;
    reg_write  <= reg_write_s;
    result_src <= result_src_s;
    imm_sel    <= imm_sel_s;
    alu_src_a  <= alu_src_a_s;
    alu_src_b  <= alu_src_b_s;
    alu_ctrl   <= alu_ctrl_s;
    output_en  <= '1';
    instr_code <= instruction;

    --------------------------------------------------------------------------
    -- Instruction decoding and immediate selection
    --------------------------------------------------------------------------
    PROCESS (op_code, funct3, funct7_bit5)
    BEGIN
        instruction <= NOP;
        
        CASE op_code IS
            WHEN OPCODE_HALT =>
                instruction <= HALT;
        
            WHEN OPCODE_LW =>
                instruction <= LW;
                
            WHEN OPCODE_SW =>
                instruction <= SW;
            
            WHEN OPCODE_IMM =>
                CASE funct3 IS
                    WHEN "000" => instruction <= ADDI;
                    WHEN "001" => instruction <= SLLI;
                    WHEN "101" => instruction <= SRLI;
                    WHEN OTHERS => instruction <= NOP;
                END CASE;
                
            WHEN OPCODE_RTYPE =>
                CASE funct3 IS
                    WHEN "000" =>
                        IF funct7_bit5 = '0' THEN
                            instruction <= ADD;
                        ELSE
                            instruction <= SUB;
                        END IF;
                    WHEN "100" => instruction <= XORR;
                    WHEN OTHERS => instruction <= NOP;
                END CASE;
            
            WHEN OPCODE_BRANCH =>
                IF funct3 = "000" THEN
                    instruction <= BEQ;
                ELSE
                    instruction <= BNE;
                END IF;
            
            WHEN OTHERS =>
                instruction <= NOP;
                
        END CASE;    
    END PROCESS;


    WITH op_code SELECT
        instr_type <=
            I WHEN OPCODE_LW | OPCODE_IMM,
            S WHEN OPCODE_SW,
            B WHEN OPCODE_BRANCH,
            R WHEN OTHERS;

    imm_sel_s <= imm_code(instr_type);

    aux <= funct7_bit5 & funct3 & op_code;

    --------------------------------------------------------------------------
    -- Sequential process: state register update
    --------------------------------------------------------------------------
    PROCESS (clock, reset)
    BEGIN
        IF reset = '1' THEN
            current_state <= RESET_INIT;
        ELSIF rising_edge(clock) THEN
            current_state <= next_state;
        END IF;
    END PROCESS;

    ----------------------------------------------------------------------------------------------------------------------
    -- Combinational process: next state and control signal logic
    -- 
    -- Note the implemented instructions and the amount of clock cycles it takes for processing:
    -- LW   - 5 Cycles (FETCH => DECODE => MEM_ADDR => MEM_READ => MEM_WB)
    -- SW   - 4 Cycles (FETCH => DECODE => MEM_ADDR => MEM_W)
    -- ADD  - 3 Cycles (FETCH => DECODE => ALU_WB)
    -- SUB  - 3 Cycles (FETCH => DECODE => ALU_WB)
    -- XOR  - 3 Cycles (FETCH => DECODE => ALU_WB)
    -- ADDI - 3 Cycles (FETCH => DECODE => ALU_WB)
    -- SLLI - 3 Cycles (FETCH => DECODE => ALU_WB)
    -- SRLI - 3 Cycles (FETCH => DECODE => ALU_WB)
    -- BNE  - 3 Cycles (FETCH => DECODE => BRANCH)
    -- BEQ  - 3 Cycles (FETCH => DECODE => BRANCH)
    -- HALT - 3 Cycles (FETCH => DECODE => STOP_HALT) **Best case scenario where reset signal is applied right away.
    --
    -- Also note that on TB simulation for system, the last cycle for all isntructions is the PC increment (In System TB)
    ----------------------------------------------------------------------------------------------------------------------
    PROCESS (current_state, op_code, instruction, zero_flag)
    BEGIN
        -- Default control signal values
        -- Instruction register and program counter updates
        pc_write_s   <= '0';
        ir_write_s   <= '0';

        -- Memory and register file write controls
        mem_write_s  <= '0';
        reg_write_s  <= '0';

        -- Source selection (multiplexer controls)
        adr_src_s    <= '0';  -- 0 = PC, 1 = result mux output.
        alu_src_a_s  <= "01"; -- Select ALU operand A source (00 = PC_old, 01 = PC, 10 = rs1_reg)
        alu_src_b_s  <= "10"; -- Select ALU operand B source (00 = rs2_reg, 01 = imm_ext, 10 = 4)
        result_src_s <= "01"; -- Select result source (00 = ALU_reg, 01 = ALU_out, 10 = data_reg)

        -- ALU operation control
        alu_ctrl_s   <= "100"; -- 100 = addition

        next_state   <= current_state;  -- default

        CASE current_state IS
            WHEN RESET_INIT =>
                next_state   <= FETCH;
                ir_write_s   <= '1';
                pc_write_s   <= '1';

            -- We prep all the signals for the decode stage here.
            WHEN FETCH =>
                next_state   <= DECODE;
                -- Have the ALU calculate the branching address in case we need to branch
                IF instruction = BEQ OR instruction = BNE THEN
                    alu_src_a_s  <= "00"; -- Use the old PC value
                    alu_src_b_s  <= "01"; -- Use the immediate value
                    -- Will be stored in the ALUs register
                END IF;
            
            -- We prep all the signals for the execution stage here.
            WHEN DECODE =>
                CASE instruction IS
                    -- NEW ISNTRUCTION: HALT
                    WHEN HALT =>
                        -- When in HALT, must wait until "reset' input signal goes high
                        -- Otherwise will stay in its execution state? Cannot progress past or else PC is incremented and then looking at next instruction.
--                        if reset = '1' then
--                            next_state <= STOP_HALT;
--                        end if;
                        
                        -- REVISED: Dont do anything in this state, when reset is applied, go to
                        -- state RESET_INIT where PC will be incremented so dont have to go to STOP_HALT
                    
                    
                    WHEN LW | SW =>
                        next_state   <= MEM_ADR;
                        alu_src_a_s  <= "10";
                        alu_src_b_s  <= "01";
                        result_src_s <= "00";
                    
                    WHEN ADD =>
                        next_state   <= ALU_WB; -- The next state will be the writeback state
                        alu_src_a_s  <= "10";   -- Need to use Register 1
                        alu_src_b_s  <= "00";   -- And Register 2
                        alu_ctrl_s   <= "100";  -- ALU Control Code for ADD is 011
                        result_src_s <= "01";   -- We need the output from the ALU
                        reg_write_s  <= '1';    -- We need to write the result to a register
                    
                    -- NEW INSTRUCTION: SUB    
                    WHEN SUB =>
                        next_state   <= ALU_WB; -- The next state will be the writeback state
                        alu_src_a_s  <= "10";   -- Need to use Register 1
                        alu_src_b_s  <= "00";   -- And Register 2
                        alu_ctrl_s   <= "101";  -- ALU Control Code for SUB is 011
                        result_src_s <= "01";   -- We need the output from the ALU
                        reg_write_s  <= '1';    -- We need to write the result to a register  
                    
                    
                    WHEN BEQ =>
                        next_state   <= BRANCH;
                        alu_src_a_s  <= "10";
                        alu_src_b_s  <= "00";
                        alu_ctrl_s   <= "101";
                        result_src_s <= "00";
                        pc_write_s   <= zero_flag;
                        
                    -- NEW INSTRUCTION: BNE    
                    WHEN BNE =>  
                        next_state   <= BRANCH;
                        alu_src_a_s  <= "10";           -- Need to use register 1
                        alu_src_b_s  <= "00";           -- And Register 2
                        alu_ctrl_s   <= "101";          -- Use subtraction to compare (101 ALU opcode)
                        result_src_s <= "00";           -- Will need the result from ALU register (the jump address)
                        pc_write_s   <= NOT(zero_flag); -- The PC will be written if the zero flag is not raised
                    
                    -- NEW INSTRUCTION: XOR
                    WHEN XORR =>
                        next_state   <= ALU_WB; -- The next state will be the writeback state
                        alu_src_a_s  <= "10";   -- Need to use Register 1
                        alu_src_b_s  <= "00";   -- And Register 2
                        alu_ctrl_s   <= "011";  -- ALU Control Code for XOR is 011
                        result_src_s <= "01";   -- We need the output from the ALU
                        reg_write_s  <= '1';    -- We need to write the result to a register
                    
                    -- NEW INSTRUCTION: SLLI    
                    WHEN SLLI =>     
                        next_state   <= ALU_WB; -- The next stage will be the writeback state
                        alu_src_a_s  <= "10";   -- Will need to shift the register value
                        alu_src_b_s  <= "01";   -- We use an extended immediate value
                        alu_ctrl_s   <= "110";  -- ALU control code for SLL is 110
                        result_src_s <= "01";   -- We need to write this back to the register r1 
                        reg_write_s  <= '1';    -- Write result back to register
                    -- NEW INSTRUCTION: SRLI    
                    WHEN SRLI =>   
                        next_state   <= ALU_WB; -- The next stage will be the writeback state
                        alu_src_a_s  <= "10";   -- Will need to shift the register value
                        alu_src_b_s  <= "01";   -- We use an extended immediate value
                        alu_ctrl_s   <= "111";  -- ALU control code for SLR is 111
                        result_src_s <= "01";   -- We need to write this back to the register r1 
                        reg_write_s  <= '1';    -- Write result back to register
                        
                    -- NEW INSTRUCTION: ADDI    
                    WHEN ADDI =>   
                        next_state   <= ALU_WB; -- The next stage will be the writeback state
                        alu_src_a_s  <= "10";   -- Will need to shift the register value
                        alu_src_b_s  <= "01";   -- We use an extended immediate value
                        alu_ctrl_s   <= "100";  -- ALU control code for ADD is 100
                        result_src_s <= "01";   -- We need to write this back to the register r1 
                        reg_write_s  <= '1';    -- Write result back to register
                    
                    WHEN OTHERS =>
                        NULL;
                END CASE;

            WHEN MEM_ADR =>
                result_src_s <= "00";
                adr_src_s    <= '1';

                CASE instruction IS
                    WHEN LW =>
                        next_state <= MEM_READ;    

                    WHEN SW =>
                        next_state   <= MEM_W;
                        mem_write_s  <= '1';

                    WHEN OTHERS =>
                        next_state <= FETCH;
                END CASE;

            WHEN MEM_READ =>
                next_state   <= MEM_WB;
                result_src_s <= "10";
                reg_write_s  <= '1';

            WHEN MEM_WB | ALU_WB | MEM_W | BRANCH | STOP_HALT =>
                next_state    <= FETCH;
                ir_write_s    <= '1';
                pc_write_s    <= '1';

            WHEN OTHERS =>
                next_state <= FETCH;

        END CASE;
    END PROCESS;

END behavioral;
