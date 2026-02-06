module uart_tb;

    reg clk = 0;
    reg reset = 1;
    reg tx_start = 0;
    reg [7:0] tx_data = 8'h55;

    wire tx;
    wire tx_busy;

    uart_tx uut (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy)
    );

    always #5 clk = ~clk; // 100 MHz clock

    initial begin
        #20 reset = 0;
        #20 tx_start = 1;
        #10 tx_start = 0;
        #200000 $stop;
    end
endmodule