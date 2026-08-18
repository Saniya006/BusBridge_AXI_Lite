# BusBridge – AXI-Lite Peripheral IP

## Project Overview

BusBridge is a SystemVerilog-based AXI4-Lite slave peripheral IP designed for memory-mapped register communication.

The design implements AXI-Lite read and write channels and provides CONTROL, STATUS, and DATA registers.

## Features

- AXI4-Lite slave interface
- Memory-mapped register access
- CONTROL register – read/write
- STATUS register – read
- DATA register – read/write
- Invalid address detection
- SLVERR response for invalid addresses
- SystemVerilog RTL implementation
- Functional simulation using Icarus Verilog
- Waveform verification using GTKWave
- RTL synthesis using Yosys
- Synthesized netlist verification
- RTL schematic generation

## Register Map

| Address | Register | Access | Description |
|---------|----------|--------|-------------|
| 0x00 | CONTROL | Read/Write | Control register |
| 0x04 | STATUS | Read | Status register |
| 0x08 | DATA | Read/Write | Data register |
| Other | Invalid | - | Returns SLVERR |

## Verification Results

### CONTROL Register

Write:

`0x00000003`

Read:

`0x00000003`

Result: **PASS**

### DATA Register

Write:

`0x12345678`

Read:

`0x12345678`

Result: **PASS**

### STATUS Register

Reset value:

`0x00000000`

Result: **PASS**

### Invalid Address

Address:

`0x00000010`

Response:

`RRESP = 0x2 (SLVERR)`

Result: **PASS**

## Synthesis Results

| Parameter | Result |
|-----------|--------|
| Wires | 56 |
| Wire bits | 341 |
| Cells | 49 |
| Processes | 0 |
| Memories | 0 |

## Tools Used

- Ubuntu / WSL
- SystemVerilog
- Icarus Verilog
- GTKWave
- Yosys
- Git / GitHub

## Project Structure

```text
BusBridge_AXI_Lite/
├── rtl/
│   └── axi_lite_slave.sv
├── tb/
│   └── tb_busbridge.sv
├── sim/
│   ├── busbridge_sim
│   └── waveform.vcd
├── synth/
│   └── axi_lite_slave_synth.v
└── reports/
    ├── axi_lite_schematic.png
    ├── axi_lite_schematic.dot
    ├── final_results.txt
    ├── netlist_verification.txt
    └── synthesis_report.txt

