module baud_rate_gen(
    input clk, 
    input rst, 
    output tx_en, 
    output rx_en
);

    parameter clk_freq = 50000000;   //50MHz
    parameter baud_rate = 9600; 

    parameter divisor_tx = clk_freq/baud_rate; 
    parameter divisor_rx = clk_freq/(16 * baud_rate);    


    reg [12:0] tx_counter;
    reg [8:0] rx_counter;


    always @(posedge clk)
    begin
        if(rst)
            tx_counter <= 1'b0;
        else
        begin
            if(tx_counter == divisor_tx-1)         // (tx_counter == 5207) -> 5208 cycles
                tx_counter <= 13'd0;
            else
                tx_counter <= tx_counter + 1'b1;
        end
    end

    always @(posedge clk)
    begin
        if(rst)
            rx_counter <= 1'b0;
        else
        begin
            if(rx_counter == divisor_rx-1)         // (rx_counter == 324) -> 325 cycles
                rx_counter <= 9'd0;
            else
                rx_counter <= rx_counter + 1'b1;
        end
    end

    assign tx_en = (tx_counter == 0 && !rst);
    assign rx_en = (rx_counter == 0 && !rst);

endmodule