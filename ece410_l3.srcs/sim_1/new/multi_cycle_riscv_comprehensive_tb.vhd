----------------------------------------------------------------------------------
-- Company: University of Alberta
-- Engineer: Matthew Chin (1799891), Kiyoshi Jim (1806660)
-- 
-- Create Date: 11/24/2026 08:30:05 PM
-- Design Name: Multi-Cycle CPU Comprehensive Signal Testbench
-- Module Name: multi_cycle_riscv_comprehensive_tb - Behavioral
-- Project Name: ECE 410 - Lab 3
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.multi_cycle_pkg.ALL;

entity multi_cycle_riscv_comprehensive_tb is
end multi_cycle_riscv_comprehensive_tb;

architecture Behavioral of multi_cycle_riscv_comprehensive_tb is
    
    signal clock       : std_logic := '0';
    signal reset       : std_logic := '0';
    signal result      : std_logic_vector(31 downto 0);
    signal instr_code  : instr;
    signal cpu_state   : state_type;
   
    SIGNAL zero_flag   : STD_LOGIC := '0';
    SIGNAL adr_src     : STD_LOGIC;
    SIGNAL pc_write    : STD_LOGIC;
    SIGNAL ir_write    : STD_LOGIC;
    SIGNAL mem_write   : STD_LOGIC;
    SIGNAL reg_write   : STD_LOGIC;
    SIGNAL funct7_bit5 : STD_LOGIC;
    SIGNAL output_en   : STD_LOGIC;
    SIGNAL result_src  : STD_LOGIC_VECTOR(1 DOWNTO 0);
    SIGNAL alu_src_a   : STD_LOGIC_VECTOR(1 DOWNTO 0);
    SIGNAL alu_src_b   : STD_LOGIC_VECTOR(1 DOWNTO 0);
    SIGNAL funct3      : STD_LOGIC_VECTOR(2 DOWNTO 0);
    SIGNAL imm_sel     : STD_LOGIC_VECTOR(2 DOWNTO 0);
    SIGNAL alu_ctrl    : STD_LOGIC_VECTOR(2 DOWNTO 0);
    SIGNAL op_code     : STD_LOGIC_VECTOR(6 DOWNTO 0);

BEGIN

    datapath : ENTITY work.multi_cycle_datapath(structural)
        PORT MAP(
            clock       => clock,
            adr_src     => adr_src,
            pc_write    => pc_write,
            ir_write    => ir_write,
            mem_write   => mem_write,
            reg_write   => reg_write,
            output_en   => output_en,
            result_src  => result_src,
            imm_sel     => imm_sel,
            alu_src_a   => alu_src_a,
            alu_src_b   => alu_src_b,
            alu_ctrl    => alu_ctrl,
            op_code     => op_code,
            funct3      => funct3,
            funct7_bit5 => funct7_bit5,
            zero_flag   => zero_flag,
            dp_out      => result

        );

    control_unit : ENTITY work.multi_cycle_controller(behavioral)
        PORT MAP(
            clock       => clock,
            reset       => reset,
            op_code     => op_code,
            funct3      => funct3,
            funct7_bit5 => funct7_bit5,
            zero_flag   => zero_flag,
            output_en   => output_en,
            adr_src     => adr_src,
            pc_write    => pc_write,
            ir_write    => ir_write,
            mem_write   => mem_write,
            reg_write   => reg_write,
            result_src  => result_src,
            imm_sel     => imm_sel,
            alu_src_a   => alu_src_a,
            alu_src_b   => alu_src_b,
            alu_ctrl    => alu_ctrl,
            
            instr_code  => instr_code,
            cpu_state   => cpu_state
        );

    halt_test : process is begin
        reset <= '1';
        WAIT FOR 2 ns;
        reset <= '0';
        WAIT FOR 2 ns;
        
        -- Go through the first 12 cycles (the first 2 LW instructions = 10 Cycles)
        -- The halt instruction needs to be decoded so from FETCH => DECODE, 2 cycles
        FOR i IN 0 TO 11 LOOP
            clock <= '1';
            WAIT FOR 4 ns;
            clock <= '0';
            WAIT FOR 4 ns;
        END LOOP;
        
        -- Will encounter a HALT instruction next, wait for 5 Cycles
        -- Should observe that the PC does not change or the output
        FOR i IN 0 to 4 LOOP
            clock <= '1';
            WAIT FOR 4 ns;
            clock <= '0';
            IF i /= 4 then
                WAIT FOR 4 ns;
            END IF;
        END LOOP;
        
        -- Apply reset signal to stop HALT instruction
        reset <= '1';
        WAIT FOR 2 ns;
        reset <= '0';
        WAIT FOR 2 ns;
        
        -- Loop for the rest of the instructions, 34 Cycles remaining
        FOR i IN 0 TO 33 LOOP
            clock <= '1';
            WAIT FOR 4 ns;
            clock <= '0';
            WAIT FOR 4 ns;
        END LOOP;
            
        
        WAIT;
    end process halt_test;

    --    non_halt_test : PROCESS IS BEGIN
    --        reset <= '1';
    --        WAIT FOR 1 ns;
    --        reset <= '0';
    --        WAIT FOR 1 ns;
    --        FOR i IN 0 TO 40 LOOP
    --            clock <= '1';
    --            WAIT FOR 2 ns;
    --            clock <= '0';
    --            WAIT FOR 2 ns;
    --        END LOOP;
    --        WAIT;
    --    END PROCESS non_halt_test;


end Behavioral;
