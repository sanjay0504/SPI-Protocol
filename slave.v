`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 28.04.2026 12:05:22
// Design Name: 
// Module Name: slave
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


module spi_slave(
    input sclk,
    input cs,
    input reset,

    input cpol,
    input cpha,

    input mosi,
    input [7:0] data_in,

    output reg miso,
    output reg [7:0] data_out
);

    reg [7:0] tx_shift;
    reg [7:0] rx_shift;
    reg [2:0] bit_counter;

    wire leading_edge;
    wire trailing_edge;

    assign leading_edge  = (cpol == 1'b0) ?  sclk : ~sclk;
    assign trailing_edge = (cpol == 1'b0) ? ~sclk :  sclk;

    wire sample_clk;
    wire shift_clk;

    assign sample_clk = (cpha == 1'b0) ? leading_edge  : trailing_edge;
    assign shift_clk  = (cpha == 1'b0) ? trailing_edge : leading_edge;

    // Load slave data when CS goes low
    always @(negedge cs or posedge reset) begin
        if (reset) begin
            tx_shift    <= 8'd0;
            rx_shift    <= 8'd0;
            bit_counter <= 3'd0;
            miso        <= 1'b0;
            data_out    <= 8'd0;
        end
        else begin
            tx_shift    <= data_in;
            rx_shift    <= 8'd0;
            bit_counter <= 3'd0;

            // For CPHA=0, first bit should be ready before first sample edge
            if (cpha == 1'b0)
                miso <= data_in[7];
        end
    end

    // Shift MISO
    always @(posedge shift_clk or posedge reset) begin
        if (reset) begin
            tx_shift <= 8'd0;
            miso     <= 1'b0;
        end
        else if (!cs) begin
            if (cpha == 1'b0) begin
                tx_shift <= {tx_shift[6:0], 1'b0};
                miso     <= tx_shift[6];
            end
            else begin
                miso     <= tx_shift[7];
                tx_shift <= {tx_shift[6:0], 1'b0};
            end
        end
    end

    // Sample MOSI
    always @(posedge sample_clk or posedge reset) begin
        if (reset) begin
            rx_shift    <= 8'd0;
            bit_counter <= 3'd0;
            data_out    <= 8'd0;
        end
        else if (!cs) begin
            rx_shift <= {rx_shift[6:0], mosi};

            if (bit_counter == 3'd7) begin
                data_out    <= {rx_shift[6:0], mosi};
                bit_counter <= 3'd0;
            end
            else begin
                bit_counter <= bit_counter + 1'b1;
            end
        end
    end

endmodule