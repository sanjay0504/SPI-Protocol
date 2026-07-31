`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04.05.2026 16:03:59
// Design Name: 
// Module Name: spi_top_tb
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


module spi_top_tb;

    reg clk;
    reg reset;
    reg start;

    reg [1:0] mode;
    reg [7:0] master_data_in;
    reg [7:0] slave_data_in;

    wire sclk;
    wire cs;
    wire mosi;
    wire miso;

    wire [7:0] master_data_out;
    wire [7:0] slave_data_out;
    wire done;

    // DUT
    spi_top uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .mode(mode),
        .master_data_in(master_data_in),
        .slave_data_in(slave_data_in),
        .sclk(sclk),
        .cs(cs),
        .mosi(mosi),
        .miso(miso),
        .master_data_out(master_data_out),
        .slave_data_out(slave_data_out),
        .done(done)
    );

    // Clock
    always #1 clk = ~clk;

    // Task for one test
    task run_test;
        input [1:0] m;
        input [7:0] m_data;
        input [7:0] s_data;
        begin
            mode = m;
            master_data_in = m_data;
            slave_data_in  = s_data;

            reset = 1; start = 0;
            #10;

            reset = 0;
            #10;

            start = 1;
            #2;
            start = 0;

            wait(done);
            #10;

            $display("--------------------------------");
            $display("Mode = %0d", m);
            $display("Master sent     = %h", m_data);
            $display("Slave received  = %h", slave_data_out);
            $display("Slave sent      = %h", s_data);
            $display("Master received = %h", master_data_out);

            if ((master_data_out == s_data) &&
                (slave_data_out == m_data))
                $display("PASS");
            else
                $display("FAIL");

            #20;
        end
    endtask

    initial begin
        clk = 0;

        // Run all 4 modes
        run_test(2'b00, 8'hCC, 8'hAA); // Mode 0
        run_test(2'b01, 8'hF0, 8'h0F); // Mode 1
        run_test(2'b10, 8'hA5, 8'h5A); // Mode 2
        run_test(2'b11, 8'h3C, 8'hC3); // Mode 3

        #50;
        $finish;
    end

endmodule
