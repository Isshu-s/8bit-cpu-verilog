// 8-bit multi-cycle CPU: FETCH -> DECODE -> EXECUTE (3 clocks per instruction)
module cpu_core (
  input  logic        clk, reset,
  input  logic [15:0] instr,
  output logic [7:0]  pc,
  output logic        mem_we,
  output logic [7:0]  mem_addr, mem_wdata
);
  localparam [1:0] FETCH = 2'd0, DECODE = 2'd1, EXECUTE = 2'd2;
  localparam [3:0] NOP=0, STORE=1, ADD=2, SUB=3, AND_=4, OR_=5, JMP=6, MOVI=7,
                   CALL=8, RET=9, PUSH=10, POP=11, BEQ=12, BNE=13, LOAD=14;

  logic [1:0]  state;
  logic [15:0] ir;
  logic [7:0]  a, b;
  logic [7:0]  regs  [0:7];
  logic [7:0]  stack [0:15];
  logic [7:0]  dmem  [0:255];
  logic [4:0]  sp;                 // 0..16
  logic        zf, cf;

  wire [3:0] op  = ir[15:12];
  wire [2:0] rd  = ir[11:9], rs1 = ir[8:6], rs2 = ir[5:3];
  wire [7:0] imm = ir[7:0];
  wire       full  = (sp == 5'd16);
  wire       empty = (sp == 5'd0);
  wire [3:0] top_idx = sp[3:0] - 4'd1;
  wire [7:0] tos    = stack[top_idx];
  wire [7:0] pc_inc = pc + 8'd1;

  logic [7:0] alu_y;
  logic       alu_c, alu_z;
  alu u_alu (.opcode(op), .a(a), .b(b), .result(alu_y), .carry(alu_c), .zero(alu_z));

  assign mem_we    = (state == EXECUTE) && (op == STORE);
  assign mem_addr  = a;
  assign mem_wdata = b;

  integer i;
  initial for (i = 0; i < 256; i = i + 1) dmem[i] = 8'h00;

  always @(posedge clk) if (mem_we && !reset) dmem[mem_addr] <= mem_wdata;

  always @(posedge clk or posedge reset) begin
    if (reset) begin
      state <= FETCH; pc <= 0; ir <= 0; a <= 0; b <= 0; sp <= 0; zf <= 0; cf <= 0;
      for (int k = 0; k < 8; k++) regs[k] <= 8'h00;
    end else begin
      case (state)
        FETCH:  begin ir <= instr; state <= DECODE; end
        DECODE: begin a <= regs[rs1]; b <= regs[rs2]; state <= EXECUTE; end
        EXECUTE: begin
          state <= FETCH;
          pc    <= pc_inc;
          case (op)
            ADD, SUB, AND_, OR_: begin regs[rd] <= alu_y; zf <= alu_z; cf <= alu_c; end
            MOVI: regs[rd] <= imm;
            LOAD: regs[rd] <= dmem[a];
            JMP:  pc <= imm;
            BEQ:  if (zf)  pc <= imm;
            BNE:  if (!zf) pc <= imm;
            CALL: begin
              pc <= imm;
              if (!full) begin stack[sp[3:0]] <= pc_inc; sp <= sp + 5'd1; end
            end
            RET:  if (!empty) begin pc <= tos; sp <= sp - 5'd1; end
            PUSH: if (!full)  begin stack[sp[3:0]] <= a; sp <= sp + 5'd1; end
            POP:  if (!empty) begin regs[rd] <= tos; sp <= sp - 5'd1; end
            default: ;                       // NOP, STORE, reserved
          endcase
        end
        default: state <= FETCH;
      endcase
    end
  end
endmodule
