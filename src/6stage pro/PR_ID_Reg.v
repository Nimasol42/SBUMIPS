module PR_ID_Reg(
    input clk, stall, IF_flush,
    input wire [31:0] PC, Instruction, Read_Data_1, Read_Data_2,
    output reg [31:0] PC_out, Instruction_out, Read_Data_1_out, Read_Data_2_out
);

    always @(posedge clk) begin
        if(stall == 1'b0) begin
            PC_out <= PC;
            Instruction_out <= Instruction;
            Read_Data_1_out <= Read_Data_1;
            Read_Data_2_out <= Read_Data_2;
        end else if (IF_flush == 1'b1) begin
            PC_out <= PC;
            Instruction_out <= 32'd0;
            Read_Data_1_out <= 32'd0;
            Read_Data_2_out <= 32'd0;
        end
    end


endmodule