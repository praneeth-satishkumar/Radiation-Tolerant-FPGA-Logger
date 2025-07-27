`timescale 1ns / 1ps

module top_tb;

    reg clk;
    reg button;
    reg rad_event_in;

    wire scl;
    wire sda;
    wire Tx;

    // Pull-up simulation for open-drain SDA
    tri1 sda_pull;
    assign sda_pull = sda;

    // Instantiate the top-level module
    top uut (
        .clk(clk),
        .button(button),
        .rad_event_in(rad_event_in),
        .scl(scl),
        .sda(sda_pull),
        .Tx(Tx)
    );

    // Clock generator (50 MHz)
    initial clk = 0;
    always #5 clk = ~clk; // 10 ns period = 50 MHz

    // Initial setup
    initial begin
        // Initialize inputs
        button = 1;
        rad_event_in = 0;

        // Hold reset for 100 ns
        #100;
        button = 0;
        #100;
        button = 1;
        #100;
        button = 0;

        // Simulate for 6 seconds
        repeat (6) begin
            simulate_1s_window;
        end

        // End simulation
        $finish;
    end

    // Task: Simulate 1-second window with random pulses
    task simulate_1s_window;
        integer i;
        begin
            for (i = 0; i < 10; i = i + 1) begin
                #100_000_000;  // Delay between pulses (100ms)
                generate_pulse;
            end
            // Wait for remainder of 1s
            #(900_000_000); // Total = 1s
        end
    endtask

    // Task: Generate a short pulse
    task generate_pulse;
        begin
            rad_event_in = 1;
            #50; // 50ns pulse
            rad_event_in = 0;
        end
    endtask

endmodule
