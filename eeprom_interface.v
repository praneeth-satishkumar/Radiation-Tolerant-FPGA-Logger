module eeprom_interface (
    input wire clk,
    input wire rst,

    input wire start_log,
    input wire [15:0] timestamp,
    input wire [15:0] count,
    input wire read_enable,
    output reg [7:0] read_data,
    output reg read_done,

    inout wire sda,
    output wire scl,

    output reg busy
);

    localparam IDLE         = 0,
               WRITE_T_HIGH = 1,
               WRITE_T_LOW  = 2,
               WRITE_C_HIGH = 3,
               WRITE_C_LOW  = 4,
               READ_START   = 5;

    reg [2:0] state;
    reg start_i2c;
    reg rw;
    reg [15:0] mem_addr;
    reg [7:0] data_in;
    wire [7:0] data_out;
    wire i2c_busy, i2c_done;

    reg [15:0] current_addr;

    i2c_master i2c_inst (
        .clk(clk),
        .rst(rst),
        .start(start_i2c),
        .rw(rw),
        .dev_addr(7'h50),
        .mem_addr(mem_addr),
        .data_in(data_in),
        .data_out(data_out),
        .busy(i2c_busy),
        .done(i2c_done),
        .sda(sda),
        .scl(scl)
    );

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            busy <= 0;
            start_i2c <= 0;
            rw <= 0;
            mem_addr <= 0;
            data_in <= 0;
            read_data <= 0;
            current_addr <= 0;
            read_done <= 0;
        end else begin
            // default assignments
            start_i2c <= 0;
            read_done <= 0;

            case (state)
                IDLE: begin
                    if (start_log && !i2c_busy && !i2c_done) begin
                        rw <= 0;
                        mem_addr <= current_addr;
                        data_in <= timestamp[15:8];
                        start_i2c <= 1;
                        busy <= 1;
                        state <= WRITE_T_HIGH;
                    end else if (read_enable && !i2c_busy && !i2c_done) begin
                        rw <= 1;
                        mem_addr <= current_addr;
                        start_i2c <= 1;
                        busy <= 1;
                        state <= READ_START;
                    end
                end

                WRITE_T_HIGH: begin
                    if (i2c_done) begin
                        mem_addr <= current_addr + 1;
                        data_in <= timestamp[7:0];
                        start_i2c <= 1;
                        state <= WRITE_T_LOW;
                    end
                end

                WRITE_T_LOW: begin
                    if (i2c_done) begin
                        mem_addr <= current_addr + 2;
                        data_in <= count[15:8];
                        start_i2c <= 1;
                        state <= WRITE_C_HIGH;
                    end
                end

                WRITE_C_HIGH: begin
                    if (i2c_done) begin
                        mem_addr <= current_addr + 3;
                        data_in <= count[7:0];
                        start_i2c <= 1;
                        state <= WRITE_C_LOW;
                    end
                end

                WRITE_C_LOW: begin
                    if (i2c_done) begin
                        current_addr <= current_addr + 4;
                        busy <= 0;
                        state <= IDLE;
                    end
                end

                READ_START: begin
                    if (i2c_done) begin
                        read_data <= data_out;
                        current_addr <= current_addr + 1;
                        read_done <= 1;
                        busy <= 0;
                        state <= IDLE;
                    end
                end

                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule
