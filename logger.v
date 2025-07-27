module logger (
    input wire clk,
    input wire rst,
    input wire rad_event_in,

    inout wire sda,
    output wire scl,

    output wire busy,
    output reg [7:0] tx_data,
    output reg tx_start,
    input wire tx_busy,
    output wire read_done
);

    wire [15:0] timestamp;
    wire tick_1s;
    wire [15:0] event_count;

    reg start_log;

    wire [7:0] read_data;
    reg read_enable;

    reg [1:0] byte_index = 0;

    timestamp_counter #(
        .CLK_FREQ_HZ(100_000_000)
    ) time_inst (
        .clk(clk),
        .rst(rst),
        .timestamp(timestamp),
        .tick_1s(tick_1s)
    );

    event_counter counter_inst (
        .clk(clk),
        .rst(rst),
        .rad_event_in(rad_event_in),
        .tick_1s(tick_1s),
        .count_out(event_count)
    );

    eeprom_interface eeprom_inst (
        .clk(clk),
        .rst(rst),
        .start_log(start_log),
        .timestamp(timestamp),
        .count(event_count),
        .read_enable(read_enable),
        .read_data(read_data),
        .read_done(read_done),
        .sda(sda),
        .scl(scl),
        .busy(busy)
    );

    // 1s trigger to write EEPROM
    reg tick_d;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            start_log <= 0;
            tick_d <= 0;
        end else begin
            tick_d <= tick_1s;
            if (tick_1s && !tick_d)
                start_log <= 1;
            else
                start_log <= 0;
        end
    end

    // READBACK FSM for UART
    localparam R_IDLE = 0, R_REQ = 1, R_WAIT = 2, R_SEND = 3;
    reg [1:0] r_state = R_IDLE;

    reg [23:0] read_timer = 0;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            read_enable <= 0;
            tx_start <= 0;
            byte_index <= 0;
            r_state <= R_IDLE;
        end else begin
            case (r_state)
                R_IDLE: begin
                    tx_start <= 0;
                    if (read_timer >= 100_000_000) begin  // every 1s
                        read_timer <= 0;
                        read_enable <= 1;
                        r_state <= R_REQ;
                    end else begin
                        read_timer <= read_timer + 1;
                    end
                end

                R_REQ: begin
                    read_enable <= 0;
                    if (read_done)
                        r_state <= R_WAIT;
                end

                R_WAIT: begin
                    if (!tx_busy) begin
                        tx_data <= read_data;
                        tx_start <= 1;
                        r_state <= R_SEND;
                    end
                end

                R_SEND: begin
                    tx_start <= 0;
                    byte_index <= byte_index + 1;
                    if (byte_index == 3)
                        r_state <= R_IDLE;
                    else
                        r_state <= R_REQ;
                end
            endcase
        end
    end

endmodule
