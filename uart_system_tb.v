`timescale 1ns/1ps

module uart_system_tb;

    reg clk;
    reg rst;
    reg tx_start;
    reg [7:0] data_in;

    wire tx;
    wire busy;

    wire [7:0] data_out;
    wire data_valid;

    // Instantiate transmitter

    uart_tx transmitter (

        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .data_in(data_in),

        .tx(tx),
        .busy(busy)

    );

    // Instantiate receiver

    uart_rx receiver (

        .clk(clk),
        .rst(rst),

        .rx(tx),

        .data_out(data_out),
        .data_valid(data_valid)

    );

    // Clock generation

    initial begin

        clk = 0;

        forever #5 clk = ~clk;

    end

    // Test sequence

    initial begin

        $dumpfile("system_waveform.vcd");
        $dumpvars(0, uart_system_tb);

        rst = 1;
        tx_start = 0;

        data_in = 8'b10101011;

        #20;
        rst = 0;

        #10;

        tx_start = 1;

        #10;

        tx_start = 0;

        #2000000;

        $finish;

    end

    // Print values

    always @(posedge clk) begin

        if (data_valid) begin

            $display(
                "Time = %0t | Received data = %b",
                $time,
                data_out
            );

        end

    end

endmodule