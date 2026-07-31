`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 28.04.2026 13:04:44
// Design Name: 
// Module Name: slave_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module slave_tb();

    reg sclk,cs,reset,mosi;
    reg [7:0] data_in;
    
    wire miso;
    wire [7:0] data_out;
    
    slave uut(.sclk(sclk), .cs(cs), .reset(reset), .mosi(mosi), .data_in(data_in), .miso(miso), .data_out(data_out));
    
    always#5 sclk = ~sclk;
    
    reg [7:0] master_test_data;
    
    initial begin
        sclk = 0;
        cs = 1;
        reset = 1;
        mosi = 0;
        
        #10 reset = 0;
        data_in = 8'b10101110;
        #20 cs = 0;
        
        master_test_data = 8'b01101001;
        
        for(integer i = 7; i >= 0; i = i-1)begin
            @(negedge sclk);
            mosi = master_test_data[i];
        end
        #20 cs = 1;
        reset = 1;
        #10 $finish;
    end
    //MISO VERIFIED
    //master_test_data to mosi is happening
    //data_out verified
    //SLAVE VERIFIED
endmodule
