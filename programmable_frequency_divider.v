// Programmable Frequency Divider Using FPGA
// Reconstructed from the source-code screenshots in the project report.
// Target: Terasic DE10-Lite / Intel MAX 10
// Tool: Intel Quartus Prime Lite 22.1

module programmable_frequency_divider (
    input  wire        CLOCK_50,
    input  wire [1:0]  KEY,
    input  wire [9:0]  SW,
    output reg  [9:0]  LEDR,
    output wire [7:0]  HEX0,
    output wire [7:0]  HEX1,
    output wire [7:0]  HEX2,
    output wire [7:0]  HEX3,
    output wire [7:0]  HEX4,
    output wire [7:0]  HEX5,
    output wire        CLK_OUT
);

    // 1. Ratio selection and KEY1 synchronization/debouncing
    reg [3:0]  ratio;
    reg [19:0] debounce_counter;
    reg [2:0]  key1_sync;
    reg        key1_stable;
    reg        key1_previous;
    wire       load_event;

    always @(posedge CLOCK_50 or negedge KEY[0]) begin
        if (!KEY[0])
            key1_sync <= 3'b111;
        else
            key1_sync <= {key1_sync[1:0], KEY[1]};
    end

    always @(posedge CLOCK_50 or negedge KEY[0]) begin
        if (!KEY[0]) begin
            debounce_counter <= 20'd0;
            key1_stable <= 1'b1;
        end
        else if (key1_sync[2] == key1_stable) begin
            debounce_counter <= 20'd0;
        end
        else if (debounce_counter == 20'd999999) begin
            key1_stable <= key1_sync[2];
            debounce_counter <= 20'd0;
        end
        else begin
            debounce_counter <= debounce_counter + 1'b1;
        end
    end

    assign load_event = key1_previous && !key1_stable;

    always @(posedge CLOCK_50 or negedge KEY[0]) begin
        if (!KEY[0]) begin
            key1_previous <= 1'b1;
            ratio <= 4'd2;
        end
        else begin
            key1_previous <= key1_stable;
            if (load_event) begin
                if (SW[3:0] >= 4'd2 && SW[3:0] <= 4'd9)
                    ratio <= SW[3:0];
            end
        end
    end

    // 2. Synchronous frequency divider
    reg [31:0] counter;
    reg        divided_clock;
    wire [3:0] low_cycles;
    wire [3:0] high_cycles;

    assign low_cycles  = ratio / 4'd2;
    assign high_cycles = (ratio + 4'd1) / 4'd2;

    always @(posedge CLOCK_50 or negedge KEY[0]) begin
        if (!KEY[0]) begin
            counter <= 0;
            divided_clock <= 1'b0;
        end
        else if (load_event) begin
            counter <= 0;
            divided_clock <= 1'b0;
        end
        else begin
            if (!divided_clock) begin
                if (counter == low_cycles - 1'b1) begin
                    counter <= 0;
                    divided_clock <= 1'b1;
                end
                else begin
                    counter <= counter + 1'b1;
                end
            end
            else begin
                if (counter == high_cycles - 1'b1) begin
                    counter <= 0;
                    divided_clock <= 1'b0;
                end
                else begin
                    counter <= counter + 1'b1;
                end
            end
        end
    end

    assign CLK_OUT = divided_clock;

    // 3. Frequency calculation in thousandths of MHz.
    // Rounding is included for display to three decimal places.
    wire [15:0] frequency_milli;
    assign frequency_milli = (16'd50000 + (ratio / 2)) / ratio;

    wire [3:0] digit_tens;
    wire [3:0] digit_ones;
    wire [3:0] digit_tenths;
    wire [3:0] digit_hundredths;
    wire [3:0] digit_thousandths;

    assign digit_tens        = (frequency_milli / 10000) % 10;
    assign digit_ones        = (frequency_milli / 1000) % 10;
    assign digit_tenths      = (frequency_milli / 100) % 10;
    assign digit_hundredths  = (frequency_milli / 10) % 10;
    assign digit_thousandths = frequency_milli % 10;

    // 4. Active-low seven-segment decoder (including decimal point bit).
    function [7:0] seg7;
        input [3:0] digit;
        begin
            case (digit)
                4'd0: seg7 = 8'b11000000;
                4'd1: seg7 = 8'b11111001;
                4'd2: seg7 = 8'b10100100;
                4'd3: seg7 = 8'b10110000;
                4'd4: seg7 = 8'b10011001;
                4'd5: seg7 = 8'b10010010;
                4'd6: seg7 = 8'b10000010;
                4'd7: seg7 = 8'b11111000;
                4'd8: seg7 = 8'b10000000;
                4'd9: seg7 = 8'b10010000;
                default: seg7 = 8'b11111111;
            endcase
        end
    endfunction

    // 5. Display frequency as XX.XXX MHz.
    assign HEX5 = 8'b11111111;
    assign HEX4 = seg7(digit_tens);
    assign HEX3 = seg7(digit_ones) & 8'b01111111; // decimal point ON
    assign HEX2 = seg7(digit_tenths);
    assign HEX1 = seg7(digit_hundredths);
    assign HEX0 = seg7(digit_thousandths);

    // 6. Status LEDs: LEDR[5:2] = ratio, LEDR[0] = divided clock.
    always @(*) begin
        LEDR = 10'b0000000000;
        LEDR[0] = divided_clock;
        LEDR[5:2] = ratio;
    end

endmodule
