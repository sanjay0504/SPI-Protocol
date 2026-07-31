`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04.05.2026 15:55:01
// Design Name: 
// Module Name: spi_top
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


module spi_top(
    input clk,
    input reset,
    input start,
    
    input [1:0] mode,
    
    input [7:0] master_data_in,
    input [7:0] slave_data_in,
    
    output sclk,
    output cs,
    output mosi,
    output miso,
    
    output [7:0] master_data_out,
    output [7:0] slave_data_out,
    output done
    );
    
    wire cpol;
    wire cpha;
    assign cpol = mode[1];
    assign cpha = mode[0];

    // Clock enable (runs only during transfer)
    wire enable;
    assign enable = (cs == 1'b0);

    spi_master master_inst(
        .clk(clk),
        .reset(reset),
        .start(start),

        .cpol(cpol),
        .cpha(cpha),

        .sclk(sclk),
        .data_in(master_data_in),
        .miso(miso),

        .mosi(mosi),
        .data_out(master_data_out),
        .cs(cs),
        .done(done)
    );

    spi_slave slave_inst(
        .sclk(sclk),
        .cs(cs),
        .reset(reset),

        .cpol(cpol),
        .cpha(cpha),

        .mosi(mosi),
        .data_in(slave_data_in),

        .miso(miso),
        .data_out(slave_data_out)
    );

    sclk_generator sclk_inst(
        .clk(clk),
        .rst(reset),
        .cpol(cpol),
        .enable(enable),
        .sclk(sclk)
    );

endmodule
