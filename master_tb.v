`timescale 1ns / 1ps

module master_tb();
    reg clk;
    //reg sclk; cannot be reg because it is output from sclk generator so it has to be a wire
    reg reset;
    reg start;
    reg [7:0] data_in;
    reg miso;
    
    wire mosi;
    wire [7:0] data_out;
    wire cs;
    wire done;
    
    //reg clk; already declared
    //reg sclk_reset; same reset for entire spi
    wire sclk;
    
    master master_uut(clk,sclk,reset,start,data_in,miso,mosi,data_out,cs,done);
    sclk_generator sclk_uut(clk,reset,sclk);
    
    always #1 clk = ~clk;
    
    initial begin
        clk = 0;
        reset = 1;
        start = 0;
        miso = 0;

        #10 reset = 0;

        data_in = 8'b10101010; 
    
        #10 start = 1;   // trigger transfer
        #2  start = 0;

        #1000 $finish;
    end //mosi and cs verified till here

    reg [7:0] random_data = 8'b11010101;
    integer i = 7;

    always @(posedge sclk) begin
        miso <= random_data[i];
    
        if(i == 0)
            i <= 7;
        else
            i <= i - 1;
    end
endmodule
