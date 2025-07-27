module timestamp_counter #(
    parameter CLK_FREQ_HZ = 100000000 // Default: 50 MHz clock
)(
    input wire clk,
    input wire rst,

    output reg [15:0] timestamp,
    output reg tick_1s
);

    localparam TICKS_PER_SEC = CLK_FREQ_HZ;

    reg [31:0] tick_counter;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            tick_counter <= 0;
            timestamp <= 0;
            tick_1s <= 0;
        end else begin
            if (tick_counter >= TICKS_PER_SEC - 1) begin
                tick_counter <= 0;
                timestamp <= timestamp + 1;
                tick_1s <= 1;
            end else begin
                tick_counter <= tick_counter + 1;
                tick_1s <= 0;
            end
        end
    end

endmodule
