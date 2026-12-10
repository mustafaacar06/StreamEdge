# StreamEdge

**Real-Time Streaming Image Processing with FPGA-Based Sobel Edge Detection**

## 1. Project Overview

StreamEdge is an FPGA-oriented image processing project designed to perform real-time edge detection on streaming grayscale image data.

The system uses a modular hardware architecture to process incoming pixels through multiple stages, including noise reduction, 3x3 sliding window generation, Sobel edge detection, and threshold-based output generation.

The project is developed using Verilog HDL and verified through simulation.

## 2. System Architecture

The processing pipeline consists of four main stages:

1. **Input Noise Filtering:** Reduces noise in the incoming pixel stream using a median-of-three filter.
2. **3x3 Sliding Window:** Generates a 3x3 pixel neighborhood using line buffers.
3. **Sobel Processing:** Performs gradient calculations to detect image edges.
4. **Thresholding and Output:** Applies thresholding to generate the final edge detection result.

## 3. My Contribution: 3x3 Sliding Window

My primary responsibility in this project is the design and verification of the 3x3 sliding window module.

The module uses two line buffers to store previous image rows and shift registers to construct a 3x3 pixel window.

### Main Features

- Parameterized image width.
- Two line buffers for previous pixel rows.
- 3x3 sliding window generation.
- Valid signal handling.
- Synchronous reset support.
- Continuous pixel stream processing.
- Support for input data gaps.

### RTL Module

`rtl/line_window_3x3.v`

### Verification

The module was tested using Icarus Verilog with different image dimensions and input conditions.

| Test | Result |
|---|---|
| 5x5 image | PASS |
| 8x5 image | PASS |
| Continuous pixel stream | PASS |
| Input valid gaps | PASS |
| Noise filter integration | PASS |
| 5x5 noisy image integration | PASS |

## 4. Sliding Window Visualization

The following animation demonstrates how the 3x3 window moves across a 5x5 image.

![3x3 Sliding Window](docs/3x3_window_sliding.gif)

## 5. Project Structure

```text
StreamEdge/
│
├── docs/
│   ├── 3x3_window_sliding.gif
│   ├── input_flow_notes.md
│   ├── noise_filter_waveform.png
│   └── startup_valid_waveform.png
│
├── rtl/
│   ├── input_noise_ctrl.v
│   └── line_window_3x3.v
│
├── sim/
│   ├── data/
│   ├── generate_window_gif.py
│   ├── prepare_inputs.py
│   ├── streamedge_sim.py
│   ├── streamedge_integration_tb.v
│   └── window_tb.v
│
└── README.md
```

## 6. Tools and Technologies

- Verilog HDL
- Icarus Verilog
- Python
- Pillow
- VS Code
- Git and GitHub

## 7. Running the Simulation

Compile the integration testbench:

```bash
iverilog -o sim/streamedge_integration_tb.vvp \
rtl/input_noise_ctrl.v \
rtl/line_window_3x3.v \
sim/streamedge_integration_tb.v
```

Run the simulation:

```bash
vvp sim/streamedge_integration_tb.vvp
```

Run the Python reference simulation:

```bash
python3 sim/streamedge_sim.py
```

Generate the sliding window animation:

```bash
python3 sim/generate_window_gif.py
```

## 8. Project Status

The 3x3 sliding window module and its integration with the input noise filtering stage have been implemented and verified through simulation.

The complete project is developed collaboratively as a modular FPGA-based image processing system.
