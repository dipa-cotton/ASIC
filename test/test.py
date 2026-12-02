# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


@cocotb.test()
async def test_project(dut):
    dut._log.info("Start")

    # Set the clock period to 100 us (10 KHz)
    clock = Clock(dut.clk, 100, unit="us")
    cocotb.start_soon(clock.start())

    # Reset
    dut._log.info("Reset")
    dut.ena.value = 1
    dut.ui_in.value = (0b101100 << 2) | 0b10
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1

    dut._log.info("Test project behavior")

    assert int(dut.uio_oe.value) == 0xFE
    await ClockCycles(dut.clk, 15002)

    uo_val = int(dut.uo_out.value)
    pattern_matched = (uo_val >> 1) & 1
    match_count = (uo_val >> 3) & 0x1F

    assert pattern_matched == 1
    assert match_count == 1

    # Keep testing the module by changing the input values, waiting for
    # one or more clock cycles, and asserting the expected output values.
