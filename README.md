# 8-bit Multi-cycle CPU

FETCH -> DECODE -> EXECUTE FSM, 8 registers, Z/C flags, 16-deep stack, 256-byte data RAM.

## ISA (16-bit: op[15:12] rd[11:9] rs1[8:6] rs2[5:3]; imm = [7:0])
0 NOP | 1 STORE [rs1]=rs2 | 2 ADD | 3 SUB | 4 AND | 5 OR | 6 JMP imm | 7 MOVI rd,imm
8 CALL imm | 9 RET | A PUSH rs1 | B POP rd | C BEQ imm | D BNE imm | E LOAD rd=[rs1] | F reserved

Stack overflow ignores the push (CALL still jumps). RET/POP on an empty stack do nothing.

## Run (Icarus)
    iverilog -g2012 -o rand rtl/alu.sv rtl/cpu_core.sv tb/tb_random.sv && vvp rand
    iverilog -g2012 -o prog rtl/*.sv tb/tb_program.sv && vvp prog

## Run (UVM 1.2; needs a simulator with randomization, covergroups and SVA)
Compile in this order, with top `tb_top` and coverage enabled:
    rtl/alu.sv rtl/cpu_core.sv sva/cpu_sva.sv uvm/cpu_if.sv uvm/cpu_pkg.sv uvm/tb_top.sv

## Status
- Directed program and 5000-instruction lockstep random test: pass (Icarus)
- UVM environment and SVA: not yet compiled or run; coverage not yet measured
