module traffic_light_fsm_tb;

    logic clk;
    logic reset;
    logic TAORB;
    logic AG, AY, AR, BG, BY, BR;

    traffic_light_fsm dut (
        .clk(clk),
        .reset(reset),
        .TAORB(TAORB),
        .AG(AG), .AY(AY), .AR(AR),
        .BG(BG), .BY(BY), .BR(BR)
    );

    // clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        reset = 1;
        TAORB = 1;
        #12;
        reset = 0;

        // Stay in S0
        #20;

        // Move to S1 then S2
        TAORB = 0;
        #80;

        // Move to S3 then S0
        TAORB = 1;
        #80;

        $finish;
    end

endmodule