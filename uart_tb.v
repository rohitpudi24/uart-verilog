`timescale 1ns/1ps

module uart_tb;

    reg clk;
    reg rst;
    reg tx_start;
    reg [7:0] data_in;

    wire tx;
    wire busy;

    // Instantiate the UART transmitter
    uart_tx uut (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .data_in(data_in),
        .tx(tx),
        .busy(busy)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;

        forever #5 clk = ~clk;
    end

    // Test sequence
    initial begin

        $dumpfile("waveform.vcd");
        $dumpvars(0, uart_tb);

        // Initialize signals
        rst = 1;
        tx_start = 0;
        data_in = 8'b11001100;

        // Hold reset
        #20;
        rst = 0;

        // Start transmission
        #10;
        tx_start = 1;

        #100000;
        tx_start = 0;

        // Wait for transmission to complete
        #2000000;

        $finish;
    end

    // Monitor signals
    always @(posedge clk) begin
        $display(
            "Time = %0t | rst = %b | tx_start = %b | busy = %b | tx = %b",
            $time,
            rst,
            tx_start,
            busy,
            tx
        );
    end

endmodule