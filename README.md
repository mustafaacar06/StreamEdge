# StreamEdge — 3-Stage Pipelined Sobel ALU (`mustafa-sobel-alu`)

This branch contains the **3-stage pipelined Sobel Arithmetic Logic Unit (ALU)** (`rtl/sobel_alu_pipelined.v`) for the **StreamEdge** FPGA image processing pipeline.

## Module Overview

### `rtl/sobel_alu_pipelined.v`
Computes Sobel edge gradient magnitude from a 3x3 grayscale pixel window (`p11`–`p33`) without hardware multipliers:

* **Stage 1 (Gradient Calculation):** Computes horizontal (`Gx`) and vertical (`Gy`) Sobel gradients using bit-shift operations (`<< 1` for weight `2`) and registers the signed 11-bit results.
* **Stage 2 (Magnitude Approximation):** Computes absolute values (`|Gx|` and `|Gy|`) and sums them via Manhattan distance (`|Gx| + |Gy|`) to optimize FPGA hardware resources.
* **Stage 3 (Output Synchronization):** Registers the final 11-bit `grad_mag` output alongside a 3-cycle delayed `valid_out` signal.

## Visual Results & Comparisons

| Input Highway Frame (`input_highway.png`) | StreamEdge Color Overlay (`streamedge_color_result.jpg`) |
| :---: | :---: |
| ![Input Highway Frame](docs/images/input_highway.png) | ![StreamEdge Color Edge Output](docs/images/streamedge_color_result.jpg) |

| Test Sample (`test.jpg`) | Threshold Comparison (`threshold_comparison.jpg`) |
| :---: | :---: |
| ![Test Sample Frame](docs/images/test.jpg) | ![Threshold Comparison](docs/images/threshold_comparison.jpg) |

*Visual results illustrating input frames, color edge overlay output from Sobel gradient magnitudes, and threshold comparison views.*

## Port Interface

| Signal | Direction | Width | Description |
| :--- | :---: | :---: | :--- |
| `clk` | Input | 1 | System clock |
| `rst` | Input | 1 | Synchronous active-high reset |
| `valid_in` | Input | 1 | Input 3x3 window valid strobe |
| `p11`..`p33` | Input | 8 each | 3x3 grayscale neighborhood pixels |
| `valid_out` | Output | 1 | Output gradient valid strobe (3-cycle latency) |
| `grad_mag` | Output | 11 | Manhattan gradient magnitude (`|Gx| + |Gy|`) |

## Branch Scope

```text
StreamEdge/
├── docs/
│   └── images/
│       ├── input_highway.png
│       ├── streamedge_color_result.jpg
│       ├── test.jpg
│       └── threshold_comparison.jpg
├── rtl/
│   └── sobel_alu_pipelined.v
└── README.md
