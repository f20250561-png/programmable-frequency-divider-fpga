# Programmable Frequency Divider Using FPGA

## Overview
A programmable frequency divider implemented in Verilog HDL on the Terasic DE10-Lite FPGA development board. The design uses the board's 50 MHz clock and supports selectable division ratios from 2 through 9.

The selected ratio is entered using `SW[3:0]` and loaded using active-low push button `KEY[1]`. `KEY[0]` resets the design. The divided clock is available on `CLK_OUT`; the calculated frequency is displayed on the onboard seven-segment displays.

## Features
- Eight selectable division ratios: 2, 3, 4, 5, 6, 7, 8 and 9.
- Synchronous counter-based clock division.
- Synchronization and debouncing for the ratio-load button.
- Seven-segment display of the calculated output frequency.
- LED status indicators for the loaded ratio and divided-clock state.
- Hardware implementation on the Terasic DE10-Lite board.

## Frequency results

| Ratio N | Switches SW[3:0] | Calculated output |
|---:|:---:|---:|
| 2 | `0010` | 25.000 MHz |
| 3 | `0011` | 16.667 MHz |
| 4 | `0100` | 12.500 MHz |
| 5 | `0101` | 10.000 MHz |
| 6 | `0110` | 8.333 MHz |
| 7 | `0111` | 7.143 MHz |
| 8 | `1000` | 6.250 MHz |
| 9 | `1001` | 5.556 MHz |

The ideal frequency relationship is:

`f_out = f_in / N`, where `f_in = 50 MHz`.

## Hardware and software
- FPGA board: Terasic DE10-Lite
- FPGA device: Intel MAX 10 (`10M50DAF484C7G`)
- HDL: Verilog
- FPGA software: Intel Quartus Prime Lite Edition 22.1
- Clock source: onboard 50 MHz oscillator

## Repository layout

```text
src/          Verilog design source
testbench/    Verilog testbench
docs/         Project notes and pin assignments
images/       Add photographs of the board and Quartus results here
```

## Build and test
1. Open Intel Quartus Prime Lite.
2. Create/open a project for the MAX 10 device `10M50DAF484C7G`.
3. Add `src/programmable_frequency_divider.v`.
4. Set `programmable_frequency_divider` as the top-level entity.
5. Apply the DE10-Lite pin assignments from your verified Quartus Pin Planner/QSF file.
6. Compile and program the board.

The testbench is in `testbench/frequency_divider_tb.v`. It checks the selected ratios and the calculated frequency value. It uses a shortened debounce wait through a hierarchical testbench force to keep simulation time manageable; this is for simulation only.

## Limitations
- The input clock is fixed at 50 MHz.
- The supported division ratios are 2 through 9.
- For odd ratios, the HIGH and LOW intervals differ by one input-clock cycle, so the duty cycle is not exactly 50%.
- The displayed frequency is calculated from the selected ratio and nominal input clock; it is not an independent measurement of the physical output.

## Future improvements
- Make the input clock configurable.
- Extend the supported division-ratio range.
- Improve duty-cycle handling for odd ratios.
- Add an independent output-frequency measurement method.

## Credits
Academic group project completed for Digital Design (F215), BITS Pilani, Dubai Campus. The repository owner should describe their own contribution accurately and acknowledge teammates where appropriate.
