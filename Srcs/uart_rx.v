module uart_rx(
    input clk,
    input rst,
    input rx,
    input rx_en,
    input rdy_clr,
    output reg rx_rdy,
    output reg [7:0] final_data
);

    reg [1:0] ns, ps; 
    parameter start_state = 2'b00, data_state = 2'b01, stop_state = 2'b10;

    reg [7:0] temp;
    reg [2:0] index;
    reg [3:0] sample;                       // 16 X oversampling counter

    always @(posedge clk)
    begin
        if (rst) ps <= start_state;
        else ps <= ns;
    end

    always @(posedge clk)
    begin
        if (rst) 
        begin
            sample <= 4'd0;
            index <= 3'd0;
            temp <= 8'd0;
            final_data <= 8'd0;
            rx_rdy <= 1'b0;
        end

        else 
        begin
            if(rdy_clr) rx_rdy <= 1'b0;

            if(rx_en)
            begin
                case(ps)

                start_state : begin
                    if(rx == 1'b0) sample <= sample + 1'b1;
                    else sample <= 4'd0;

                    if(sample == 4'd15) 
                    begin
                        sample <= 4'd0;
                        index <= 3'd0;
                        temp <= 8'd0;
                    end
                end
                data_state : begin
                    if(sample == 4'd15) sample <= 4'd0;
                    else sample <= sample + 1'b1;

                    if(sample == 4'd8)
                    begin
                        temp[index] <= rx;
                        index <= index+1'b1;
                    end
                end

                stop_state : begin
                    if(sample == 4'd15)
                    begin
                        final_data <= temp;
                        rx_rdy <= 1'b1;
                        sample <= 4'd0;
                    end
                    else sample <= sample + 1'b1;
                end
                endcase
            end
        end
    end

    always @(*)
    begin
        ns = ps;

        case(ps)

        start_state : begin
            if (sample == 4'd15) ns = data_state;
        end

        data_state : begin
            if(sample == 4'd15 && index == 3'd7) ns = stop_state;
        end

        stop_state : begin
            if (sample == 4'd15) ns = start_state;
        end

        default : ns = start_state;
        endcase
    end

endmodule


