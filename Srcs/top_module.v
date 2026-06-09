`include "uart_tx.v"
`include "uart_rx.v"
`include "baud_rate_gen.v"


module top(
    input clk, 
    input rst,
    input wr_en,
    input rdy_clr,
    input [7:0] data_in,
    output [7:0] final_data,
    output tx_busy,
    output rx_rdy
);

    wire tx_temp;
    wire tx_clk_en;
    wire rx_clk_en;


    baud_rate_gen baudrate_gen(
        .clk(clk), 
        .rst(rst), 
        .tx_en(tx_clk_en), 
        .rx_en(rx_clk_en)
);

    uart_tx transmitter(
        .clk(clk), 
        .rst(rst),
        .wr_en(wr_en),
        .tx_en(tx_clk_en),
        .data_in(data_in),
        .tx(tx_temp),
        .tx_busy(tx_busy)
);

    uart_rx receiver(
        .clk(clk),
        .rst(rst),
        .rx(tx_temp),
        .rx_en(rx_clk_en),
        .rdy_clr(rdy_clr),
        .rx_rdy(rx_rdy),
        .final_data(final_data)
);

endmodule