`timescale 1ns/1ps

module frequency_divider_tb;
    reg CLOCK_50;
    reg [1:0] KEY;
    reg [9:0] SW;

    wire [9:0] LEDR;
    wire [7:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
    wire CLK_OUT;

    programmable_frequency_divider dut (
        .CLOCK_50(CLOCK_50),
        .KEY(KEY),
        .SW(SW),
        .LEDR(LEDR),
        .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2),
        .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5),
        .CLK_OUT(CLK_OUT)
    );

    // 50 MHz clock: 20 ns period
    initial CLOCK_50 = 1'b0;
    always #10 CLOCK_50 = ~CLOCK_50;

    // Press KEY1 (active-low) and accelerate the debounce wait
    // by moving the internal debounce counter close to its threshold.
    task load_ratio;
        input [3:0] selected_ratio;
        begin
            SW[3:0] = selected_ratio;
            KEY[1] = 1'b0;
            repeat (5) @(posedge CLOCK_50);
            force dut.debounce_counter = 20'd999999;
            @(posedge CLOCK_50);
            release dut.debounce_counter;
            repeat (8) @(posedge CLOCK_50);
            KEY[1] = 1'b1;
            repeat (8) @(posedge CLOCK_50);
        end
    endtask

    task check_ratio;
        input [3:0] selected_ratio;
        input [15:0] expected_milli_mhz;
        begin
            load_ratio(selected_ratio);
            if (dut.ratio !== selected_ratio)
                $display("FAIL: ratio %0d was not loaded", selected_ratio);
            else if (dut.frequency_milli !== expected_milli_mhz)
                $display("FAIL: ratio %0d frequency mismatch: got %0d expected %0d",
                         selected_ratio, dut.frequency_milli, expected_milli_mhz);
            else
                $display("PASS: ratio %0d -> %0d thousandths of MHz",
                         selected_ratio, dut.frequency_milli);
        end
    endtask

    initial begin
        KEY = 2'b11;
        SW = 10'b0;
        // KEY0 reset is active-low.
        KEY[0] = 1'b0;
        repeat (5) @(posedge CLOCK_50);
        KEY[0] = 1'b1;
        repeat (5) @(posedge CLOCK_50);

        check_ratio(4'd2, 16'd25000);
        check_ratio(4'd3, 16'd16667);
        check_ratio(4'd4, 16'd12500);
        check_ratio(4'd5, 16'd10000);
        check_ratio(4'd6, 16'd8333);
        check_ratio(4'd7, 16'd7143);
        check_ratio(4'd8, 16'd6250);
        check_ratio(4'd9, 16'd5556);

        $display("Test sequence completed.");
        $finish;
    end
endmodule
