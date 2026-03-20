module traffic_light_fsm (
    input  logic clk,
    input  logic reset,
    input  logic TAORB,

    output logic AG, AY, AR,   // Street A: Green, Yellow, Red
    output logic BG, BY, BR    // Street B: Green, Yellow, Red
);

    // State encoding
    typedef enum logic [1:0] {
        S0 = 2'b00,
        S1 = 2'b01,
        S2 = 2'b10,
        S3 = 2'b11
    } state_t;

    state_t current_state, next_state;

    logic [2:0] timer;   // enough to count 0..5

    //==================================================
    // 1) State register
    //==================================================
    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            current_state <= S0;
        else
            current_state <= next_state;
    end

    //==================================================
    // 2) Timer register
    //    Counts only in S1 and S3
    //==================================================
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            timer <= 3'd0;
        end
        else begin
            if (current_state == S1 || current_state == S3) begin
                if (timer < 3'd5)
                    timer <= timer + 3'd1;
                else
                    timer <= timer; // hold at 5
            end
            else begin
                timer <= 3'd0;
            end
        end
    end

    //==================================================
    // 3) Next-state logic
    //==================================================
    always_comb begin
        next_state = current_state;

        case (current_state)
            S0: begin
                if (TAORB)
                    next_state = S0;
                else
                    next_state = S1;
            end

            S1: begin
                if (timer < 3'd5)
                    next_state = S1;
                else
                    next_state = S2;
            end

            S2: begin
                if (~TAORB)
                    next_state = S2;
                else
                    next_state = S3;
            end

            S3: begin
                if (timer < 3'd5)
                    next_state = S3;
                else
                    next_state = S0;
            end

            default: next_state = S0;
        endcase
    end

    //==================================================
    // 4) Output logic
    //==================================================
    always_comb begin
        // default all off
        AG = 1'b0; AY = 1'b0; AR = 1'b0;
        BG = 1'b0; BY = 1'b0; BR = 1'b0;

        case (current_state)
            S0: begin
                AG = 1'b1;
                BR = 1'b1;
            end

            S1: begin
                AY = 1'b1;
                BR = 1'b1;
            end

            S2: begin
                AR = 1'b1;
                BG = 1'b1;
            end

            S3: begin
                AR = 1'b1;
                BY = 1'b1;
            end

            default: begin
                AG = 1'b1;
                BR = 1'b1;
            end
        endcase
    end

endmodule