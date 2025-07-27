module top (
    input wire clk,             // 50 MHz system clock
    input wire button,          // Debounced reset button
    input wire rad_event_in,    // Pulse input (switch or Geiger module)

    output wire scl,            // I2C clock line
    inout wire sda,             // I2C data line

    output wire Tx         // UART TX output (to USB-to-serial module)
);

    // Internal wires
    wire reset;
    wire busy;
    wire tick_1s;
    wire [15:0] timestamp;
    wire [15:0] count;

    wire tx_start;
    wire tx_busy;
    wire [7:0] tx_data;
    wire baud_tick;
    wire baud_reset;

    wire [7:0] read_data;
    wire read_done;

    // Reset debounce
    reset_button rst_btn (
        .clk(clk),
        .b(button),
        .reset(reset)
    );

    // Instantiate logger module (timestamp + event counter + EEPROM logging)
    logger log_core (
        .clk(clk),
        .rst(reset),
        .rad_event_in(rad_event_in),
        .sda(sda),
        .scl(scl),
        .busy(busy),
        .tx_data(tx_data),
        .tx_start(tx_start),
        .tx_busy(tx_busy),
        .read_done(read_done)
    );

    // UART baudrate generator (9600 baud from 50 MHz clock)
    baudrate_gen baud_gen (
        .clk(clk),
        .reset(reset),
        .baud_reset_tx(baud_reset),
        .tick(baud_tick)
    );

    // UART transmitter (sends one byte at a time)
    uart_tx uart (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .baud_tick(baud_tick),
        .baud_reset(baud_reset),
        .Tx(Tx),
        .tx_busy(tx_busy)
    );

endmodule
