`timescale 1ns/1ps
module tb_program;
  logic clk = 0, reset = 1;
  always #5 clk = ~clk;
  cpu_top dut (.clk, .reset);
  initial begin
    $dumpfile("cpu.vcd"); $dumpvars(0, tb_program);
    repeat (2) @(negedge clk); reset = 0;
    repeat (150) @(negedge clk);
    if (dut.core.regs[3] === 8'd15 && dut.core.regs[4] === 8'd15 && dut.core.sp === 0)
      $display("PASS: sum 5..1 = %0d, call/return ok", dut.core.regs[4]);
    else $display("FAIL: R3=%0d R4=%0d", dut.core.regs[3], dut.core.regs[4]);
    $finish;
  end
endmodule
