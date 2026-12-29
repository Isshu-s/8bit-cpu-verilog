module alu (
  input  logic [3:0] opcode,
  input  logic [7:0] a, b,
  output logic [7:0] result,
  output logic       carry, zero
);
  always @(*) begin
    carry = 1'b0;
    case (opcode)
      4'h2:    {carry, result} = {1'b0, a} + {1'b0, b};   // ADD
      4'h3:    {carry, result} = {1'b0, a} - {1'b0, b};   // SUB (carry = borrow)
      4'h4:    result = a & b;
      4'h5:    result = a | b;
      default: result = 8'h00;
    endcase
    zero = (result == 8'h00);
  end
endmodule
