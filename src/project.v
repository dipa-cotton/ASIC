/*
 * Copyright (c) 2026 Diya Panthulu
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_heart (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

  // All output pins must be assigned. If not used, assign to 0.
  assign uo_out  = ui_in + uio_in;  // Example: ou_out is the sum of ui_in and uio_in
  assign uio_out = 0;
  assign uio_oe  = 8'b1111_1110;

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, clk, rst_n, 1'b0};
  wire [1:0] mode = ui_in[1:0];
  wire [5:0] target_pattern = ui_in[7:2];
  //heartbeat + arrhythmia generator
  reg [11:0] slot_timer;
  wire       slot_tick = (slot_timer == 12'd2499);

  always @(posedge clk) begin
    if (!rst_n || slot_tick)
        slot_timer <= 12'd0;
    else
        slot_timer <= slot_timer + 12'd1;
  end

  reg [2:0] slot_idx;
  always @(posedge clk) begin
    if (!rst_n)
        slot_idx <= 3'd0;
    else if (slot_tick)
        slot_idx <= slot_idx + 3'd1;
  end
  reg gen_beat;
  always @(*) begin
    case (mode)
        2'b00:   gen_beat = (slot_idx == 3'd0) || (slot_idx == 3'd4);
        2'b01:   gen_beat = (slot_idx[0] == 1'b0);
        2'b10:   gen_beat = (slot_idx == 3'd0) || (slot_idx == 3'd2) || 
                            (slot_idx == 3'd3) || (slot_idx == 3'd7);
        default: gen_beat = uio_in[0]; // Mode 11: use external input stream
    endcase
  end
  wire active_stream = (mode == 2'b11) ? uio_in[0] : gen_beat;
  //pulse pattern detector
  reg [5:0] shift_reg;
  reg [4:0] match_count;
  reg       pattern_matched;
  wire [5:0] next_shift = {shift_reg[4:0], active_stream};
  wire       is_match   = (next_shift == target_pattern);

  always @(posedge clk) begin
    if (!rst_n) begin
        shift_reg       <= 6'd0;
        match_count     <= 5'd0;
        pattern_matched <= 1'b0;
    end else if (slot_tick) begin
        shift_reg       <= next_shift;
        pattern_matched <= is_match;
        if (is_match)
            match_count <= match_count + 5'd1;
    end
  end
  //interval analyzer
  wire [2:0] recent_beats = shift_reg[0] + shift_reg[1] + shift_reg[2] +
                            shift_reg[3] + shift_reg[4] + shift_reg[5];
  wire fast_alert = (recent_beats >= 3'd3);
  //output pin assignments
  assign uo_out  = {match_count, fast_alert, pattern_matched, active_stream};
  assign uio_out = {shift_reg[1:0], shift_reg[5:1], 1'b0};

  wire _unused = &{ena, uio_in[7:1], 1'b0};


endmodule
