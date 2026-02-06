module uart_tx (
    input clk,
    input reset,
    input tx_start,
    input [7:0] tx_data,
    output reg tx,
    output reg tx_busy
);

    parameter BAUD_DIV = 10416; // For 9600 baud @ 100MHz
    reg [13:0] baud_cnt = 0;
    reg baud_tick = 0;

    reg [3:0] bit_cnt = 0;
    reg [9:0] shift_reg;

    always @(posedge clk) begin
        if (reset) begin
            baud_cnt <= 0;
            baud_tick <= 0;
        end else if (baud_cnt == BAUD_DIV) begin
            baud_cnt <= 0;
            baud_tick <= 1;
        end else begin
            baud_cnt <= baud_cnt + 1;
            baud_tick <= 0;
        end
    end

    always @(posedge clk) begin
        if (reset) begin
            tx <= 1'b1;
            tx_busy <= 0;
            bit_cnt <= 0;
        end else if (tx_start && !tx_busy) begin
            shift_reg <= {1'b1, tx_data, 1'b0}; // stop, data, start
            tx_busy <= 1;
            bit_cnt <= 0;
        end else if (baud_tick && tx_busy) begin
            tx <= shift_reg[0];
            shift_reg <= shift_reg >> 1;
            bit_cnt <= bit_cnt + 1;

            if (bit_cnt == 9) begin
                tx_busy <= 0;
                tx <= 1'b1;
            end
        end
    end
endmodule
