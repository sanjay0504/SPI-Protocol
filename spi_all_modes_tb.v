`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04.05.2026 15:15:50
// Design Name: 
// Module Name: spi_all_modes_tb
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


module spi_all_modes_tb();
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

    // System clock
    always #1 clk = ~clk;

    // Task to run one SPI mode
    task run_spi_test;
        input [1:0] mode;
        input [7:0] master_val;
        input [7:0] slave_val;
        begin
            case(mode)
                2'd0: begin cpol = 0; cpha = 0; end
                2'd1: begin cpol = 0; cpha = 1; end
                2'd2: begin cpol = 1; cpha = 0; end
                2'd3: begin cpol = 1; cpha = 1; end
            endcase

            master_data_in = master_val;
            slave_data_in  = slave_val;

            reset = 1;
            start = 0;
            #20;

            reset = 0;
            #20;

            start = 1;
            #4;
            start = 0;

            wait(done);
            #20;

            $display("--------------------------------------");
            $display("MODE %0d  CPOL=%0b CPHA=%0b", mode, cpol, cpha);
            $display("Master sent     = %h", master_data_in);
            $display("Slave received  = %h", slave_data_out);
            $display("Slave sent      = %h", slave_data_in);
            $display("Master received = %h", master_data_out);

            if ((master_data_out == slave_data_in) &&
                (slave_data_out == master_data_in)) begin
                $display("RESULT: PASS");
            end
            else begin
                $display("RESULT: FAIL");
            end

            #50;
        end
    endtask

    initial begin
        clk = 0;
        reset = 0;
        start = 0;
        cpol = 0;
        cpha = 0;
        master_data_in = 8'd0;
        slave_data_in  = 8'd0;

        run_spi_test(2'd0, 8'hCC, 8'hAA); // Mode 0
        run_spi_test(2'd1, 8'hF0, 8'h0F); // Mode 1
        run_spi_test(2'd2, 8'hA5, 8'h5A); // Mode 2
        run_spi_test(2'd3, 8'h3C, 8'hC3); // Mode 3

        #100;
        $finish;
    end

endmodule
