`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.04.2026 11:03:42
// Design Name: 
// Module Name: master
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

module sclk_generator(
    input clk,        // system clock
    input rst,        // reset
    input cpol,       // clock polarity
    input enable,     // enable SCLK (active during transfer)

    output reg sclk
);

    reg [3:0] count;

    always @(posedge clk) begin
        if (rst) begin
            count <= 4'd0;
            sclk  <= cpol;   // idle level depends on CPOL
        end 
        else if (enable) begin
            if (count == 4'd7) begin   // adjust for frequency
                sclk  <= ~sclk;        // toggle clock
                count <= 4'd0;
            end 
            else begin
                count <= count + 1;
            end
        end 
        else begin
            // when not enabled ? hold idle level
            sclk <= cpol;
            count <= 4'd0;
        end
    end

endmodule
