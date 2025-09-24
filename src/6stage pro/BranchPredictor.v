module branch_predictor (
    input         clk,
    input         reset,
    input         branch_valid,
    input         branch_taken,
    output        prediction
);

    localparam GBHR_SIZE = 7;
    localparam TABLE_SIZE = (1 << GBHR_SIZE);

    // Convention: 0 = strongly not taken, 1 = weakly not taken,
    // 2 = weakly taken, 3 = strongly taken.
    reg [1:0] local_predictor_table [0:TABLE_SIZE-1];

    // Global Branch History Register (GBHR) to hold the last 7 branch outcomes.
    reg [GBHR_SIZE-1:0] GBHR;

    wire [1:0] current_counter;
    assign current_counter = local_predictor_table[GBHR];

    assign prediction = (current_counter >= 2);

    integer i;
    always @(posedge clk) begin
        if (reset) begin
            GBHR <= {GBHR_SIZE{1'b0}};
            for (i = 0; i < TABLE_SIZE; i = i + 1) begin
                local_predictor_table[i] <= 2;
            end
        end else if (branch_valid) begin
            if (branch_taken) begin
                if (local_predictor_table[GBHR] < 2'b11)
                    local_predictor_table[GBHR] <= local_predictor_table[GBHR] + 1;
            end else begin
                if (local_predictor_table[GBHR] > 2'b00)
                    local_predictor_table[GBHR] <= local_predictor_table[GBHR] - 1;
            end

            GBHR <= { GBHR[GBHR_SIZE-2:0], branch_taken };
        end
    end

endmodule