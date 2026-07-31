`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04.05.2026 10:49:16
// Design Name: 
// Module Name: spi_integration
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

module spi_integration();

    reg clk;
    reg reset;
    reg start;

    reg cpol;
    reg cpha;

    reg [7:0] master_data_in;
    reg [7:0] slave_data_in;

    wire sclk;
    wire cs;
    wire mosi;
    wire miso;

    wire [7:0] master_data_out;
    wire [7:0] slave_data_out;
    wire done;
    
    wire enable;
    assign enable = (cs == 0);

    // MASTER
    spi_master master_uut(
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

    // SLAVE
    spi_slave slave_uut(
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

    // SCLK GENERATOR
    sclk_generator sclk_uut(
        .clk(clk),
        .rst(reset),
        .cpol(cpol),
        .enable(enable),
        .sclk(sclk)
    );

    // SYSTEM CLOCK
    always #1 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        start = 0;

        // MODE 3
        cpol = 1'b0;
        cpha = 1'b0;

        master_data_in = 8'b11001100; // CC
        slave_data_in  = 8'b10101010; // AA

        #10 reset = 0;

        #10 start = 1;
        #4  start = 0;

        wait(done);

        #10;

        #100 $finish;
    end

endmodule