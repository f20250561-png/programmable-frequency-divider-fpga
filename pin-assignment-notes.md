# DE10-Lite pin assignment notes

The project report lists these general I/O assignments. Verify them against the original Quartus Pin Planner/QSF file before using them in a new project.

| Signal | FPGA pin |
|---|---|
| CLOCK_50 | PIN_P11 |
| KEY[0] | PIN_B8 |
| KEY[1] | PIN_A7 |
| SW[0] | PIN_C10 |
| SW[1] | PIN_C11 |
| SW[2] | PIN_D12 |
| SW[3] | PIN_C12 |
| LEDR[0] | PIN_A8 |
| LEDR[2] | PIN_A10 |
| LEDR[3] | PIN_B10 |
| LEDR[4] | PIN_D13 |
| LEDR[5] | PIN_C13 |
| CLK_OUT | PIN_V10 |

The report also contains a seven-segment display pin table, but its extracted formatting is difficult to verify reliably. Do not copy display pin assignments from this note. Export the complete, verified assignments from Quartus Pin Planner as a `.qsf` file and add that file here.

This repository intentionally does not include an automatically generated `.qsf` because an incomplete or incorrectly transcribed pin map could cause hardware configuration errors.
