`include "top_module.v"

module uart_tb;

  
  reg clk;
  reg rst;
  reg wr_en;
  reg rdy_clr;
  reg [7:0] data_in;

  wire rx_rdy;
  wire tx_busy;
  wire [7:0] final_data;

  
  top dut (.clk(clk),
    .rst(rst),
    .wr_en(wr_en),
    .rdy_clr(rdy_clr),
    .data_in(data_in),
    .rx_rdy(rx_rdy),
    .tx_busy(tx_busy),
    .final_data(final_data)
  );

  initial begin
    clk = 1'b0;
    rst = 1'b0;
    wr_en = 1'b0;
    rdy_clr = 1'b0;
    data_in = 1'b0;
  end

  
  always #10 clk = ~clk;

  
  initial begin
    $dumpfile("uart.vcd");
    $dumpvars(0, uart_tb);
  end

  
  task send_byte(input [7:0] d_in);         
  begin
    @(negedge clk);
    data_in = d_in;
    wr_en   = 1'b1;
    @(negedge clk);
    wr_en   = 1'b0;
  end
  endtask

  task clear_ready;
  begin
    @(negedge clk);
    rdy_clr = 1'b1;
    @(negedge clk);
    rdy_clr = 1'b0;
  end
  endtask


  initial begin
   
   @(negedge clk)
   rst = 1'b1 ;

   @(negedge clk)
   rst = 1'b0 ;

    send_byte(8'h41);    
    wait(!tx_busy);          
    wait(rx_rdy);            
    $display("Data Received = %h", final_data);
    clear_ready;

    send_byte(8'h42);
    wait(!tx_busy);
    wait(rx_rdy);
    $display("Data Received = %h", final_data);
    clear_ready;

    #1000000;
    $finish;
  end

endmodule
