module InstructionMemory(
    input clk,
    input [31:0] pc,
    output reg [31:0] readdata
);

reg [31:0] instructionMemory [0:1023];

initial begin
    instructionMemory[0] = 32'h01095020 ; // Fibonacci 1
    instructionMemory[1] = 32'hAC0A0000 ; // Fibonacci 2
    instructionMemory[2] = 32'h01495822 ; // Fibonacci 3
    instructionMemory[3] = 32'h1168FFFC ; // Fibonacci 4  
    instructionMemory[4] = 32'hAC0A0000 ; // Fibonacci 5
    instructionMemory[5] = 32'h01896024 ; // Fibonacci 6
    instructionMemory[6] = 32'h01C96826 ; // Fibonacci 7
    instructionMemory[7] = 32'h02097028 ; // Fibonacci 8
    instructionMemory[8] = 32'h0249782A ; // Fibonacci 9
    instructionMemory[9] = 32'h0289802C ; // Fibonacci 10
    instructionMemory[10] = 32'h28AA0006 ; // lsti
    instructionMemory[11] = 32'h13C50002 ; // beq
    instructionMemory[12] = 32'hAC210000 ; // sw
end

always @ (pc) begin
    readdata <= instructionMemory[pc >> 2];
end

endmodule
