module event_counter (
    input wire clk,
    input wire rst,

    input wire rad_event_in,    // Pulse input from simulated or real Geiger module
    input wire tick_1s,         // 1-second pulse from timestamp_counter

    output reg [15:0] count_out     // Number of events detected in the last second
);

    reg [15:0] count;
    reg rad_event_d1;

    // Edge detection for rad_event_in
    wire rising_edge;
    assign rising_edge = rad_event_in & ~rad_event_d1;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rad_event_d1 <= 0;
            count <= 0;
        end else begin
            rad_event_d1 <= rad_event_in;

            if (tick_1s) begin
                // Reset counter at the end of each 1-second window
                count_out <= count;
                count <= 0;
            end else if (rising_edge) begin
                count <= count + 1;
            end
        end
    end

endmodule