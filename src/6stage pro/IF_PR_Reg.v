module IF_PR_reg(
    input clk, hold, IF_flush,
    input wire [31:0] PCplus4, instrIn,
    output reg [31:0] instrOut, PCplus4Out
);

    always @(posedge clk) begin
        if(hold == 1'b0) begin
            PCplus4Out <= PCplus4;
            instrOut <= instrIn;
        end else if (IF_flush == 1'b1) begin
            PCplus4Out <= PCplus4;
            instrOut <= 32'do;
        end
    end

endmodule