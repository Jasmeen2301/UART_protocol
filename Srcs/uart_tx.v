module uart_tx(
    input clk, 
    input rst,
    input wr_en,                           
    input tx_en,                
    input [7:0] data_in,               // 8 bit data
    output reg tx,                     // serial output data
    output tx_busy
);

    reg [1:0] ps, ns;
    parameter idle_state = 2'b00, start_state = 2'b01, data_state = 2'b10, stop_state = 2'b11;

    reg [7:0] data_reg;
    reg [2:0] index;

    always @(posedge clk) 
    begin
        if(rst) ps <= idle_state;
        else ps <= ns;
    end

    always @(posedge clk) 
    begin  
        if(rst) 
        begin
            data_reg <= 8'd0;
            index <= 3'd0;
            tx <= 1'b1;
        end

        else
        begin
            if(ps == idle_state && wr_en)
            begin
                data_reg <= data_in;
                index <= 3'd0;
            end
            
            if(tx_en)
            begin
                case(ps)
                idle_state : tx <= 1'b1;

                start_state : tx <= 1'b0;

                data_state : begin
                            tx <= data_reg[index];
                            index <= index+1'b1;
                end

                stop_state : tx <= 1'b1;

                endcase
            end
        end

    end

    always @(*)
    begin

        ns = ps;

        case(ps)

        idle_state : if(wr_en) ns = start_state;

        start_state : if(tx_en) ns = data_state;

        data_state : if(tx_en && index == 3'd7) ns = stop_state;     

        stop_state : if(tx_en) ns = idle_state;

        endcase
    end

    assign tx_busy = (ps != idle_state);

endmodule

