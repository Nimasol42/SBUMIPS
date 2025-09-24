module ControlUnit (
  input [5:0] opCode ,
  output reg registerDestination,
  output reg branch,
  output reg memoryRead,
  output reg memoryToRegister,
  output reg [3:0] ALUop,
  output reg memoryWrite,
  output reg AluSrc,
  output reg registerWrite,
  input reset
); 
  always @(posedge reset)begin
   registerDestination <= 1'b0;
   branch <= 1'b0;
   memoryRead <= 1'b0;
   memoryToRegister <= 1'b0;
   ALUop <= 4'b0000;
   memoryWrite <= 1'b0;
   AluSrc <= 1'b0;
   registerWrite <= 1'b0;
  end
  always@(opCode) begin
      case (opCode)
        6'b000000:    // Rtype       
          begin
          registerDestination<=1 ;
          branch<=0 ;
          memoryRead<=0 ;
          memoryToRegister<=0 ;
          memoryWrite<=0 ;
          AluSrc<=0 ;
          registerWrite<=1 ;
          ALUop<=4'b0010 ;
          end
        6'b001010: //slti
        begin
          registerDestination<=0 ;
          branch<=0 ;
          memoryRead<=0 ;
          memoryToRegister<=0 ;
          memoryWrite<=0 ;
          AluSrc<=1 ;
          registerWrite<=1 ;
          ALUop<=4'b0101 ;
        end
        6'b100011:  begin // lw
          registerDestination<=0 ;
          branch<=0 ;
          memoryRead<=1 ;
          memoryToRegister<=1 ;
          memoryWrite<=0 ;
          AluSrc<=1 ;
          registerWrite<=1 ;
          ALUop<=4'b0000 ;
          end
        6'b101011:  begin   //sw      
        $display("Stroe detected");
          branch<=0 ;
          memoryRead<=0 ;
          memoryToRegister<=0 ;
          memoryWrite<=1 ;
          AluSrc<=1 ;
          registerWrite<=0 ;
          ALUop<=4'b0000 ;
          end
        6'b000100:     //beq      
          begin
          branch<= 1;
          memoryRead<=0 ;
          memoryToRegister<=0 ;
          memoryWrite<=0 ;
          AluSrc<=0 ;
          registerWrite<=0 ;
          ALUop<=4'b0001 ;
          end
      endcase
  end 
endmodule


module RegisterFile(
    input clock,
    input [4:0] readRegister1, 
    input [4:0] readRegister2, 
    input [4:0] RegisterAddress, 
    input [31:0] WriteData,
    input writeSignal, 
    output reg [31:0] ReadData1, 
    output reg [31:0] ReadData2, 
    input reset
);

    reg [31:0] registers[0:31];

    always @(posedge reset) begin
        registers[0] <= 32'h00000000;
        registers[1] <= 32'h00000000;
        // saving constant 1
        registers[31] <= 32'h00000001;
    end

    always @(readRegister1, readRegister2) begin
        ReadData1 <= registers[readRegister1];
        ReadData2 <= registers[readRegister2];
    end

    always @(negedge clock) begin
        if (writeSignal == 1) begin
            registers[RegisterAddress] <= WriteData;
        end
    end

    always @(posedge clock) begin
        $display("Fib(1) : %d", registers[1]);
        $display("Fib(2) : %d", registers[2]);
        $display("Fib(3) : %d", registers[3]);
        $display("Fib(4) : %d", registers[4]);
        $display("Fib(5) : %d", registers[5]);
        $display("Fib(6) : %d", registers[6]);
        $display("Fib(7) : %d", registers[7]);
        $display("Fib(8) : %d", registers[8]);
        $display("Fib(9) : %d", registers[9]);
        $display("Fib(10) : %d", registers[10]);
        $display("register 10 (lst) : %d", registers[10]);
        #1500;  
    end
endmodule

module Comparator(
    input [31:0]input1 ,
    input [31:0]input2 ,
    output result
);
assign result = (input1 == input2) ? 1'b1 : 1'b0;
endmodule

module Mux3x1_32Bits(
    output reg [31:0] result,
    input [31:0] input1, 
	input [31:0] input2, 
	input [31:0] input3,
    input [1:0] select
);
always @(input1, input2, input3, select) begin
    case(select)
        2'b00: begin 
			result = input1;
		end
        2'b01: begin 
			result = input2;
		end
        2'b10: begin
			 result = input3;
		end
        default: result = 32'bx;
    endcase
end

endmodule

module SignExtend (
    input [15:0] input1,
    output reg [31:0] result
);
always @(input1) begin
    if (input1[15] == 1)  begin     
        result = {16'hffff, input1};
    end
    else if (input1[15] == 0) begin
         result = {16'h0000, input1};
    end
    else begin
        result = 32'hxxxx_xxxx;
    end
end
endmodule

module ShiftLeft2(
    output [31:0] result,
    input [31:0] input1
);
assign result = input1 << 2;
endmodule

module HazardDetectionUnit(
  input ID_ExMemRead,
  input EX_MemMemRead,
  input [4:0] ID_Ex_Rt,
  input [31:0] IF_ID_Instr,
  output reg holdPC,
  output reg holdIF_ID,
  output reg muxSelector
);
  initial begin
	holdPC <= 0;
	holdIF_ID <= 0;
	muxSelector <= 0;
	end
  always@(ID_ExMemRead or ID_Ex_Rt or IF_ID_Instr) begin
      if (ID_ExMemRead && (holdPC == 1'b0) && (holdIF_ID == 1'b0)) begin
          if(ID_Ex_Rt==IF_ID_Instr[25:21] || ID_Ex_Rt==IF_ID_Instr[20:15] )begin
              holdPC<=1;
              holdIF_ID<=1;
              muxSelector<=1;
          end
      end
        // beq opcode 
      else if((IF_ID_Instr [31:26]==6'b000100) && (holdPC == 1'b0) && (holdIF_ID == 1'b0)) begin
          holdPC<=1;
          holdIF_ID<=1;
          muxSelector<=1;
      end
      else begin
          holdPC<=0;
          holdIF_ID<=0;
          muxSelector<=0;     
      end    
    end
endmodule

module Mux2x1_10Bits(
    output reg [9:0] result,
    input [9:0] input1,
    input [9:0] input2,
    input select
);
always @(input1, input2, select) begin
    case(select)
        1'b0: begin 
			result = input1; 
		end
        1'b1: begin 
			result = input2;
		end
        default: result = 10'bx;
    endcase
end
endmodule


module ID_EX_reg (
  input wire clock , 
  input wire registerWrite,
  input wire memoryToRegister,
  input wire memoryWrite,
  input wire memoryRead,
  input wire ALUSrc,
  input wire[3:0] ALUOp,
  input wire registerDestination,
  input wire [31:0] PCplus4 ,
  input wire [31:0] data1Input ,
  input wire [31:0] data2Input,
  input wire [31:0] signExtendResultInput ,
  input wire[14:0] registerAddressInput ,
  output reg [31:0] PCplus4out ,
  output reg [31:0] data1Output ,
  output reg [31:0] data2Output ,
  output reg [31:0] signExtendResultOutput ,
  output reg [4:0]rsOut ,
  output reg [4:0]rtOut ,
  output reg [4:0]rdOut,
  output reg registerWriteOutput,
  output reg memoryToRegisterOutput,
  output reg memoryWriteOutput,
  output reg memoryReadOutput,
  output reg ALUSrcOut,
  output reg [3:0]ALUOpOut,
  output reg registerDestinationOut
);
  always @(posedge clock)
    begin
      PCplus4out <= PCplus4;
      data1Output <= data1Input;
      data2Output <= data2Input;
      signExtendResultOutput <= signExtendResultInput;
      rsOut <= registerAddressInput[14:10];
      rtOut <= registerAddressInput[9:5];
      rdOut <= registerAddressInput[4:0];
      registerWriteOutput <= registerWrite;
      memoryToRegisterOutput <= memoryToRegister;
      memoryWriteOutput <= memoryWrite;
      memoryReadOutput <= memoryRead;
      ALUSrcOut <= ALUSrc;
      ALUOpOut <= ALUOp;
      registerDestinationOut <= registerDestination;
    end
endmodule
