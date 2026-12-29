`timescale 1ns/1ps
module tb_random;
  logic clk = 0, reset = 1;
  logic [15:0] instr = 0;
  logic [7:0]  pc, mem_addr, mem_wdata;
  logic        mem_we;
  always #5 clk = ~clk;
  cpu_core dut (.*);

  // reference model
  reg [7:0] r[0:7], s[0:15], m[0:255];
  reg [7:0] mpc; integer msp, errors = 0, n, k; reg z, c;
  integer opcount[0:15], taken = 0, not_taken = 0, ovf = 0, unf = 0;

  task model(input [15:0] x);
    reg [3:0] op; reg [2:0] rd; reg [7:0] a, b, imm, nxt; reg [8:0] t;
    begin
      op = x[15:12]; rd = x[11:9]; a = r[x[8:6]]; b = r[x[5:3]]; imm = x[7:0];
      nxt = mpc + 8'd1; mpc = nxt; opcount[op]++;
      case (op)
        1:  m[a] = b;
        2,3,4,5: begin
          t = (op==2) ? a + b : (op==3) ? {1'b0,a} - {1'b0,b} : (op==4) ? {1'b0,a & b} : {1'b0,a | b};
          r[rd] = t[7:0]; z = (t[7:0]==0); c = t[8];
        end
        6:  mpc = imm;
        7:  r[rd] = imm;
        8:  begin mpc = imm; if (msp<16) begin s[msp] = nxt; msp++; end else ovf++; end
        9:  if (msp>0) begin msp--; mpc = s[msp]; end else unf++;
        10: if (msp<16) begin s[msp] = a; msp++; end else ovf++;
        11: if (msp>0) begin msp--; r[rd] = s[msp]; end else unf++;
        12: if (z)  begin mpc = imm; taken++; end else not_taken++;
        13: if (!z) begin mpc = imm; taken++; end else not_taken++;
        14: r[rd] = m[a];
      endcase
    end
  endtask

  task check;
    begin
      for (k=0;k<8;k++) if (dut.regs[k] !== r[k]) begin errors++; $display("R%0d mismatch @%0d", k, n); end
      if (pc !== mpc || dut.sp !== msp || dut.zf !== z || dut.cf !== c) begin
        errors++; $display("state mismatch @%0d pc=%h exp=%h", n, pc, mpc);
      end
    end
  endtask

  initial begin
    for (k=0;k<8;k++) r[k]=0;
    for (k=0;k<256;k++) m[k]=0;
    for (k=0;k<16;k++) opcount[k]=0;
    mpc=0; msp=0; z=0; c=0;
    repeat (2) @(negedge clk); reset = 0;
    for (n=0;n<5000;n++) begin
      instr = $urandom;
      // bias phases so the stack reaches full and empty
      if ((n/250)%4==1 && $urandom%2) instr[15:12] = ($urandom%2) ? 4'h8 : 4'hA;
      if ((n/250)%4==2 && $urandom%2) instr[15:12] = ($urandom%2) ? 4'h9 : 4'hB;
      repeat (3) @(negedge clk);
      model(instr); check;
      if (errors > 10) n = 5000;
    end
    for (k=0;k<256;k++) if (dut.dmem[k] !== m[k]) errors++;
    $write("opcode hits:"); for (k=0;k<16;k++) $write(" %0d", opcount[k]); $display("");
    $display("branch taken=%0d not_taken=%0d stack_overflow=%0d underflow=%0d", taken, not_taken, ovf, unf);
    $display("%s: 5000 random instructions, errors=%0d", errors ? "FAIL" : "PASS", errors);
    $finish;
  end
endmodule
