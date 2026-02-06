module uart_rx (
    input clk,
    input reset,
    input rx,
    output reg [7:0] rx_data,
    output reg rx_done
);

    parameter BAUD_DIV = 10416;
    reg [13:0] baud_cnt = 0;
    reg baud_tick = 0;

    reg [3:0] bit_cnt = 0;
    reg [7:0] data_reg;
    reg receiving = 0;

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
            rx_done <= 0;
            receiving <= 0;
            bit_cnt <= 0;
        end else if (!receiving && rx == 0) begin
            receiving <= 1;
            bit_cnt <= 0;
        end else if (receiving && baud_tick) begin
            data_reg[bit_cnt] <= rx;
            bit_cnt <= bit_cnt + 1;

            if (bit_cnt == 7) begin
                receiving <= 0;
                rx_data <= data_reg;
                rx_done <= 1;
            end
        end else begin
            rx_done <= 0;
        end
    end
endmodule