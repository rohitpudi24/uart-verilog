module uart_tx(

    input clk,
    input rst,
    input tx_start,
    input [7:0] data_in,

    output reg tx,
    output reg busy

);

    // State definitions

    parameter IDLE  = 2'b00;
    parameter START = 2'b01;
    parameter DATA  = 2'b10;
    parameter STOP  = 2'b11;

    // For 50 MHz clock and 9600 baud

    parameter BAUD_COUNT = 5208;

    // Registers

    reg [1:0] state;
    reg [2:0] bit_counter;
    reg [7:0] data_reg;

    reg [12:0] baud_counter;
    reg baud_tick;

    //-------------------------------------------------
    // Baud-rate generator
    //-------------------------------------------------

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

    //-------------------------------------------------
    // UART transmitter FSM
    //-------------------------------------------------

    always @(posedge clk)
    begin

        if (rst)
        begin

            state <= IDLE;
            tx <= 1'b1;
            busy <= 1'b0;
            bit_counter <= 0;
            data_reg <= 0;

        end

        else
        begin

            case (state)

                //---------------------------------
                // IDLE
                //---------------------------------

                IDLE:
                begin

                    tx <= 1'b1;
                    busy <= 1'b0;

                    if (tx_start)
                    begin

                        data_reg <= data_in;
                        bit_counter <= 0;
                        busy <= 1'b1;
                        baud_counter<=0;

                        state <= START;

                    end

                end

                //---------------------------------
                // START
                //---------------------------------

                START:
                begin

                    if (baud_tick)
                    begin

                        tx <= 1'b0;
                        state <= DATA;

                    end

                end

                //---------------------------------
                // DATA
                //---------------------------------

                DATA:
                begin

                    if (baud_tick)
                    begin

                        tx <= data_reg[bit_counter];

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

                        tx <= 1'b1;
                        busy <= 1'b0;

                        state <= IDLE;

                    end

                end

            endcase

        end

    end

endmodule