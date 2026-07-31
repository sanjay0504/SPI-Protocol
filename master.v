`timescale 1ns / 1ps

module spi_master(
    input clk,
    input reset,
    input start,

    input cpol,
    input cpha,

    input sclk,
    input [7:0] data_in,
    input miso,

    output reg mosi,
    output reg [7:0] data_out,
    output reg cs,
    output reg done
);

    // FSM states
    reg [1:0] state;

    parameter IDLE     = 2'b00;
    parameter LOAD     = 2'b01;
    parameter TRANSFER = 2'b10;
    parameter DONE     = 2'b11;

    reg [7:0] shift_reg;
    reg [2:0] bit_counter;

    // SCLK edge detector
    reg sclk_prev;

    wire sclk_posedge;
    wire sclk_negedge;

    always @(posedge clk) begin
        if (reset)
            sclk_prev <= cpol;
        else
            sclk_prev <= sclk;
    end

    assign sclk_posedge =  sclk & ~sclk_prev;
    assign sclk_negedge = ~sclk &  sclk_prev;

    // SPI mode edge selection
    wire leading_edge;
    wire trailing_edge;

    assign leading_edge  = (cpol == 1'b0) ? sclk_posedge : sclk_negedge;
    assign trailing_edge = (cpol == 1'b0) ? sclk_negedge : sclk_posedge;

    wire sample_edge;
    wire shift_edge;

    assign sample_edge = (cpha == 1'b0) ? leading_edge  : trailing_edge;
    assign shift_edge  = (cpha == 1'b0) ? trailing_edge : leading_edge;

    always @(posedge clk) begin
        if (reset) begin
            state       <= IDLE;
            shift_reg   <= 8'd0;
            bit_counter <= 3'd0;

            mosi        <= 1'b0;
            data_out    <= 8'd0;
            cs          <= 1'b1;
            done        <= 1'b0;
        end
        else begin
            case (state)

                IDLE: begin
                    cs   <= 1'b1;
                    done <= 1'b0;

                    if (start)
                        state <= LOAD;
                end

                LOAD: begin
                    cs          <= 1'b0;
                    done        <= 1'b0;
                    shift_reg   <= data_in;
                    bit_counter <= 3'd7;

                    // For CPHA=0, first bit must be ready before first sample edge
                    if (cpha == 1'b0)
                        mosi <= data_in[7];

                    state <= TRANSFER;
                end

                TRANSFER: begin
                    cs   <= 1'b0;
                    done <= 1'b0;

                    // Change MOSI on shift edge
                    if (shift_edge) begin
                        mosi <= shift_reg[7];
                    end

                    // Sample MISO on sample edge
                    if (sample_edge) begin
                        shift_reg <= {shift_reg[6:0], miso};

                        if (bit_counter == 3'd0)
                            state <= DONE;
                        else
                            bit_counter <= bit_counter - 1'b1;
                    end
                end

                DONE: begin
                    cs       <= 1'b1;
                    done     <= 1'b1;
                    data_out <= shift_reg;
                    state    <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

endmodule