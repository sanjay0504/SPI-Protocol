`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.04.2026 16:28:51
// Design Name: 
// Module Name: sclk_generator_tb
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


module sclk_generator_tb();
    reg clk,rst; 
    wire sclk; 
    sclk_generator uut(.clk(clk), .rst(rst), .sclk(sclk)); 
    always #1 clk = ~clk; 
    initial begin 
        clk = 0; rst = 1; #20 
        rst = 0; #800 
        $finish; 
    end
endmodule
