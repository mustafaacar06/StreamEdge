# StreamEdge — 3-Stage Pipelined Sobel ALU (`mustafa-sobel-alu`)

This branch implements and verifies the **3-stage pipelined Sobel Arithmetic Logic Unit (ALU)** for the **StreamEdge** FPGA image processing pipeline.

## Module Overview

### `rtl/sobel_alu_pipelined.v`
Computes the Sobel edge gradient magnitude from a 3×3 grayscale pixel window (`p11`–`p33`) without hardware multipliers:

* **Stage 1 (Gradient Calculation):** Computes horizontal (`Gx`) and vertical (`Gy`) Sobel gradients using bit-shift operations (`<< 1` for weight `2`) and registers the signed 11-bit results.
* **Stage 2 (Magnitude Approximation):** Computes absolute values (`|Gx|` and `|Gy|`) and sums them via Manhattan distance (`|Gx| + |Gy|`) to save FPGA DSP/LUT resources.
* **Stage 3 (Output Synchronization):** Registers the final 11-bit `grad_mag` output alongside a 3-cycle delayed `valid_out` handshake signal.

## Port Interface

| Signal | Direction | Width | Description |
| :--- | :---: | :---: | :--- |
| `clk` | Input | 1 | System clock |
| `rst` | Input | 1 | Synchronous active-high reset |
| `valid_in` | Input | 1 | Input 3×3 window valid strobe |
| `p11`..`p33` | Input | 8 each | 3×3 grayscale neighborhood pixels |
| `valid_out` | Output | 1 | Output gradient valid strobe (3-cycle latency) |
| `grad_mag` | Output | 11 | Manhattan gradient magnitude (`\|Gx\| + \|Gy\|`) |

## Directory Structure (Branch Scope)

```text
StreamEdge/
├── rtl/
│   └── sobel_alu_pipelined.v
├── sim/
│   └── sobel_tb.v
└── README.md
