
module ALU32Bit(
    input wire signed [31:0] data1, 
    input wire signed [31:0] data2, 
    input wire [3:0] ALUControl, 
    input wire [4:0] shiftAmount,
    input wire reset,
    output reg overflow, 
    output reg zero, 
    output reg signed [31:0] result
);
wire [31:0] neg_data2;
assign neg_data2 = -data2;
always @(posedge reset)begin 
    zero <= 1'b0;
end
always @(ALUControl, data1, data2) begin
    case (ALUControl)
        4'b0000: begin // add
            $display("data 1 : %d , data2: %d " , data1,data2);
            result <= data1 + data2;
            if (data1[31] == data2[31] && result[31] == ~data1[31]) begin
                overflow <= 1'b1;
            end
            else begin
                overflow <= 1'b0;
            end
        end
        4'b0001: begin // sub also used for branch
            result <= data1 + neg_data2;
            #50
            if (result == 0 )begin 
                $display("beq taken");
            end
            else begin
                $display("beq notTaken %d %d" , data1 ,data2);
            end
        end
        4'b1000: begin // less
            if (data1 < data2)begin
                $display("is less than");
                result <= 1;
            end
            else begin
                result <= 0;
            end
        end
    endcase
    if (data1 == data2) begin
        zero <= 1'b1;
    end
    else
        zero <= 1'b0;
end
endmodule



module ALUControl(
    input [3:0] ALUOp,
    input [5:0] funct,
	output reg [3:0] ALUControl
);
always @(*)begin
        case (ALUOp)
            4'b0000: begin
				ALUControl = 4'b0000;
			end
            4'b0001: begin 
				ALUControl = 4'b0001;
			end
            4'b0101: begin 
				ALUControl = 4'b1000;
			end
            4'b0010: begin
                case (funct)
                    6'b100000: begin 
						ALUControl = 4'b0000;
					end
                    6'b100010: begin 
						ALUControl = 4'b0001; 
					end
                    6'b101010: begin 
						ALUControl = 4'b1000;
					end
                    default: ALUControl = 4'bxxxx;
                endcase
            end
            default: ALUControl = 4'bxxxx;
        endcase
    end
endmodule


module Mux2x1_5Bits(
    output reg [4:0] result,
    input [4:0] input1,
    input [4:0] input2,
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
		default: result = 5'bx;
    endcase
end
endmodule


module EX_MemReg (
  input clock,
  input registerWrite,
  input memoryToRegister,
  input memoryWrite,
  input memoryRead,
  input [31:0] ALUresult,
  input [31:0] writeData,
  input [4:0] writeRegister,
  output reg registerWriteOut,
  output reg memoryToRegisterOut,
  output reg memoryWriteOut,
	output reg memoryReadOut,
  output reg [31:0] ALUresultOut,
  output reg [31:0] writeDataOut,
  output reg [4:0] writeRegisterOut
);
always@(posedge clock)begin
      writeDataOut <= writeData;
      memoryToRegisterOut <= memoryToRegister;
      writeRegisterOut <= writeRegister;    
      registerWriteOut <= registerWrite;
      memoryWriteOut <= memoryWrite;
      memoryReadOut <= memoryRead;
      ALUresultOut <= ALUresult;
end
endmodule

module ForwardingUnit (
  input EX_MemRegwrite,
  input [4:0] EX_MemWriteReg,
  input Mem_WbRegwrite,
  input [4:0] Mem_WbWriteReg,
  input [4:0] ID_Ex_Rs,
  input [4:0] ID_Ex_Rt,
  output reg [1:0] upperMux_sel,
  output reg [1:0] lowerMux_sel,
  output reg [1:0] comparatorMux1Selector,
  output reg [1:0] comparatorMux2Selector
);
  always@(EX_MemRegwrite or EX_MemWriteReg or Mem_WbRegwrite or Mem_WbWriteReg or ID_Ex_Rs or ID_Ex_Rt)begin
    //forwarding from ALU to ALU & from ALU to ID stage
      if(EX_MemRegwrite && EX_MemWriteReg)  begin
          if (EX_MemWriteReg==ID_Ex_Rs)begin
            upperMux_sel<=2'b10;
            comparatorMux1Selector<=2'b01;
          end
          else //no forwarding
          begin
          upperMux_sel<=2'b00;
          comparatorMux1Selector<=2'b00;
          end  
          if(EX_MemWriteReg==ID_Ex_Rt)begin
            lowerMux_sel<=2'b10;
            comparatorMux2Selector<=2'b01;
          end
          else //no forwarding
          begin
          lowerMux_sel<=2'b00;
          comparatorMux2Selector<=2'b00;
          end
      end
      else if (Mem_WbRegwrite && Mem_WbWriteReg)   //forwarding from Memorystage to ALU & from Memorystage to ID stage
        begin
          if ((Mem_WbWriteReg==ID_Ex_Rs) && (EX_MemWriteReg!=ID_Ex_Rs))
            begin
            upperMux_sel<=2'b01;
            comparatorMux1Selector<=2'b10;
            end
          else //no forwarding
          begin
          upperMux_sel<=2'b00;
          comparatorMux1Selector<=2'b00;
          end 
          if((Mem_WbWriteReg==ID_Ex_Rt) && (EX_MemWriteReg==ID_Ex_Rt) )
          begin
            lowerMux_sel<=2'b01;
            comparatorMux2Selector<=2'b10;
          end
          else //no forwarding
          begin
          lowerMux_sel<=2'b00;
          comparatorMux2Selector<=2'b00;
          end
        end
      else begin
         //No forwarding             
          upperMux_sel<=2'b00;
          lowerMux_sel<=2'b00;
          comparatorMux1Selector<=2'b00;
          comparatorMux2Selector<=2'b00;
          
       end
        
  end
endmodule
