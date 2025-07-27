module i2c_master (
    input wire clk,
    input wire rst,

    input wire start,
    input wire rw, // 0 = write, 1 = read
    input wire [6:0] dev_addr,
    input wire [15:0] mem_addr,
    input wire [7:0] data_in,
    output reg [7:0] data_out,

    output reg busy,
    output reg done,

    inout wire sda,
    output reg scl
);

    parameter CLK_DIV = 500; // For 100kHz SCL with 100MHz clk

    // Internal registers
    reg [15:0] clk_cnt = 0;
    reg scl_en = 0;
    reg sda_out = 1, sda_oe = 0;
    reg [7:0] byte_buffer = 8'h00;
    reg [3:0] bit_cnt = 0;
    reg [3:0] state = 0;

    wire sda_in;
    assign sda = sda_oe ? sda_out : 1'bz;
    assign sda_in = sda;

    localparam [3:0]
        IDLE        = 0,
        START       = 1,
        DEV_ADDR    = 2,
        ADDR_HIGH   = 3,
        ADDR_LOW    = 4,
        WRITE_BYTE  = 5,
        DEV_ADDR_R  = 6,
        READ_BYTE   = 7,
        STOP        = 8,
        DONE_STATE  = 9;

    always @(posedge clk) begin
        if (rst) begin
            clk_cnt   <= 0;
            scl_en    <= 0;
            scl       <= 1;
            sda_out   <= 1;
            sda_oe    <= 0;
            bit_cnt   <= 0;
            busy      <= 0;
            done      <= 0;
            state     <= IDLE;
            data_out  <= 8'h00;
        end else begin
            // Clock divider for SCL
            if (clk_cnt == CLK_DIV - 1) begin
                clk_cnt <= 0;
                scl_en  <= ~scl_en;

                if (scl_en == 0) begin // Falling edge of SCL
                    case (state)
                        IDLE: begin
                            done <= 0;
                            if (start) begin
                                busy      <= 1;
                                sda_out   <= 0; // START condition
                                sda_oe    <= 1;
                                scl       <= 1;
                                state     <= START;
                            end
                        end

                        START: begin
                            scl        <= 0;
                            byte_buffer <= {dev_addr, rw}; // rw = 0 (write), 1 (read)
                            bit_cnt     <= 7;
                            state       <= DEV_ADDR;
                        end

                        DEV_ADDR: begin
                            sda_out <= byte_buffer[bit_cnt];
                            bit_cnt <= bit_cnt - 1;
                            if (bit_cnt == 0)
                                state <= (rw == 0) ? ADDR_HIGH : DEV_ADDR_R;
                        end

                        ADDR_HIGH: begin
                            byte_buffer <= mem_addr[15:8];
                            bit_cnt     <= 7;
                            state       <= WRITE_BYTE;
                        end

                        ADDR_LOW: begin
                            byte_buffer <= mem_addr[7:0];
                            bit_cnt     <= 7;
                            state       <= WRITE_BYTE;
                        end

                        WRITE_BYTE: begin
                            sda_out <= byte_buffer[bit_cnt];
                            bit_cnt <= bit_cnt - 1;
                            if (bit_cnt == 0) begin
                                if (state == WRITE_BYTE && byte_buffer == mem_addr[15:8]) begin
                                    byte_buffer <= mem_addr[7:0];
                                    bit_cnt     <= 7;
                                    state       <= ADDR_LOW;
                                end else if (byte_buffer == mem_addr[7:0]) begin
                                    byte_buffer <= data_in;
                                    bit_cnt     <= 7;
                                    state       <= WRITE_BYTE;
                                end else begin
                                    state <= STOP;
                                end
                            end
                        end

                        DEV_ADDR_R: begin
                            // Send repeated start for read
                            sda_out     <= 1;
                            scl         <= 1;
                            sda_out     <= 0;
                            scl         <= 0;
                            byte_buffer <= {dev_addr, 1'b1}; // Read
                            bit_cnt     <= 7;
                            state       <= DEV_ADDR; // reuse for read address
                        end

                        READ_BYTE: begin
                            sda_oe <= 0; // release SDA for reading
                            data_out[bit_cnt] <= sda_in;
                            bit_cnt <= bit_cnt - 1;
                            if (bit_cnt == 0)
                                state <= STOP;
                        end

                        STOP: begin
                            sda_out <= 0;
                            sda_oe  <= 1;
                            scl     <= 1;
                            sda_out <= 1; // STOP condition
                            state   <= DONE_STATE;
                        end

                        DONE_STATE: begin
                            busy     <= 0;
                            done     <= 1;
                            sda_oe   <= 0;
                            scl      <= 1;
                            state    <= IDLE;
                        end

                        default: state <= IDLE;
                    endcase
                end
            end else begin
                clk_cnt <= clk_cnt + 1;
            end
        end
    end
endmodule
