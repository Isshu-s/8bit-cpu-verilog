module cpu_top #(parameter PROGRAM = "program.hex") (input logic clk, reset);
  logic [15:0] imem [0:255];
  logic [7:0]  pc, mem_addr, mem_wdata;
  logic        mem_we;
  integer i;
  initial begin
    for (i = 0; i < 256; i = i + 1) imem[i] = 16'h0000;   // NOP
    $readmemh(PROGRAM, imem);
  end
  cpu_core core (.clk, .reset, .instr(imem[pc]), .pc, .mem_we, .mem_addr, .mem_wdata);
endmodule
