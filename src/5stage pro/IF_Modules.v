module Adder (
    input wire signed [31:0]input1, 
    input wire signed [31:0]input2,
    output wire [31:0] result
);
assign result = input1 + input2 ;
endmodule

module PC (
  input clock , 
  input wire [31:0] nextPC ,
  output reg [31:0] outPC ,
  input reset ,
  input holdPC
);
always@(posedge reset) begin
  outPC <= 32'hFFFFFFFC;
end
always @(posedge clock)begin
  //to support stalls from hazard detection unit
	if (holdPC==0) begin
    outPC <= nextPC;
	end
end
endmodule

module InstructionMemory(
    input clock,
    input [31:0] pc ,
    output reg [31:0] readData
);
reg [31:0] instructionMemory [0:1060];
initial begin
    instructionMemory[0] = 32'h8C000000 ; //lw 
    instructionMemory[4] = 32'h8C010001 ; //lw 
    instructionMemory[12] = 32'h00011020 ; // F(2)
    instructionMemory[16] = 32'h00221820 ; // F(3) 
    instructionMemory[24] = 32'h00622020; // F(4)
    instructionMemory[32] = 32'h00832820; // F(5)
    instructionMemory[44] = 32'h00A43020 ; // F(6)
    instructionMemory[52] = 32'h00C53820 ; // F(7)
    instructionMemory[60] = 32'h00E64020 ; // F(8)
    instructionMemory[68] = 32'h01074820 ; // F(9)
    instructionMemory[76] = 32'h01285020 ; // F(10)
    instructionMemory[80] = 32'hAC310000 ; // sw  
end
always @ (pc)begin  
    readData <= instructionMemory[pc];
end             
endmodule




module IF_ID_reg(
  input clk ,
  input wire[31:0] PCplus4 ,
  input wire[31:0] instrIn ,
  output reg [31:0] instrOut ,
  input hold,
  output reg[31:0] PCplus4Out,
  input IF_flush
);
  always @(posedge clk)
    begin
      if (hold==1'b0) begin   
      PCplus4Out<=PCplus4;
      instrOut <= instrIn;   
      end
      else if (IF_flush==1'b1) begin
          PCplus4Out<=PCplus4; 
          instrOut<=32'b0;
      end
    end
endmodule
