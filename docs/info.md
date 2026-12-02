<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

This project combines a Heartbeat & Arrhythmia Generator with a Configurable 6-bit Pulse Pattern Detector:

1. **Heartbeat Generator:** Divides the 10 kHz clock into 0.25-second time slots (`2,500` cycles per slot) and generates repeating 8-slot pulse sequences based on `ui_in[1:0]`:
   - `00`: Normal rhythm (~60 BPM)
   - `01`: Fast rhythm (~120 BPM)
   - `10`: Arrhythmia rhythm (irregular double and skipped beats)
   - `11`: External serial input stream via `uio_in[0]`
2. **Pulse Pattern Detector:** Shifts the active pulse stream through a 6-bit shift register on every time slot and compares it against the 6-bit target pattern set on `ui_in[7:2]`. Each match asserts `uo_out[1]` and increments the 5-bit match counter on `uo_out[7:3]`.
3. **Interval Analyzer:** Counts active pulses inside the 6-slot shift window and asserts `uo_out[2]` (tachycardia alert) when 3 or more beats occur within the window.

## How to test

1. Set `ui_in[1:0] = 2'b10` (Arrhythmia mode) and `ui_in[7:2] = 6'b101100` (target pattern).
2. Apply a 10 kHz clock on `clk` and pulse `rst_n` low to reset.
3. Observe `uo_out[0]` for the generated heartbeat pulses, `uo_out[1]` for pattern match flags, `uo_out[2]` for the fast-rhythm alert, and `uo_out[7:3]` for the cumulative match count.


## External hardware
Optional LEDs on `uo_out[7:0]` to visualize heartbeat pulses, pattern matches, alerts, and the binary match counter
(Or DIP switches on `ui_in[7:0]` to select the mode and target pattern.)
