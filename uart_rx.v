 module uart_rx(

    input clk,
    input rst,
    input rx,

    output reg [7:0] data_out,
    output reg data_valid

);

    // State definitions

    parameter IDLE  = 2'b00;
    parameter START = 2'b01;
    parameter DATA  = 2'b10;
    parameter STOP  = 2'b11;

    // For 50 MHz clock and 9600 baud

    parameter BAUD_COUNT = 5208;
    parameter HALF_BAUD = BAUD_COUNT / 2;

    // Registers

    reg [1:0] state;
    reg [2:0] bit_counter;
    reg [7:0] data_reg;

    reg [12:0] baud_counter;
    reg baud_tick;

    //-----------------------------------------
    // Baud-rate generator
    //-----------------------------------------

    always @(posedge clk)
    begin

        if (rst)
        begin
            baud_counter <= 0;
            baud_tick <= 0;
        end

        else
        begin

            if (baud_counter == BAUD_COUNT - 1)
            begin
                baud_counter <= 0;
                baud_tick <= 1;
            end

            else
            begin
                baud_counter <= baud_counter + 1;
                baud_tick <= 0;
            end

        end

    end

    //-----------------------------------------
    // UART receiver FSM
    //-----------------------------------------

    always @(posedge clk)
    begin

        if (rst)
        begin

            state <= IDLE;
            bit_counter <= 0;
            data_reg <= 0;
            data_out <= 0;
            data_valid <= 0;

        end

        else
        begin

            case (state)

                //---------------------------------
                // IDLE
                //---------------------------------

                IDLE:
                begin

                    data_valid <= 0;

                    if (rx == 0)
                    begin

                        // Synchronize with transmitter

                        baud_counter <= 0;

                        state <= DATA;

                    end

                end

                //---------------------------------
                // DATA
                //---------------------------------
            START:
            begin

                if (baud_counter == HALF_BAUD)
                begin

                    // Confirm that the line is still low

                    if (rx == 0)
                    begin

                        bit_counter <= 0;

                        baud_counter <= 0;

                        state <= DATA;

                    end

                    else
                    begin

                        // False start

                        state <= IDLE;

                    end

                end

            end
                DATA:
                begin

                    if (baud_tick)
                    begin

                        data_reg[bit_counter] <= rx;

                        if (bit_counter == 3'd7)
                        begin
                            state <= STOP;
                        end

                        else
                        begin
                            bit_counter <= bit_counter + 1;
                        end

                    end

                end

                //---------------------------------
                // STOP
                //---------------------------------

                STOP:
                begin

                    if (baud_tick)
                    begin

                        data_out <= data_reg;
                        data_valid <= 1;

                        state <= IDLE;

                    end

                end

            endcase

        end

    end

endmodule