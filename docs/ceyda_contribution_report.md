# Ceyda's Contribution Report
## 3×3 Sliding Window Implementation and Verification

**Project:** StreamEdge – FPGA-Based Sobel Edge Detection  
**Contributor:** Ceyda  
**Branch:** `ceyda-window-3x3`  
**Contribution Area:** 3×3 Sliding Window, Line Buffers, Simulation and Verification

---

## 1. Contribution Overview

This contribution focuses on implementing and verifying the 3×3 sliding window architecture required for the StreamEdge image processing pipeline.

The main objective was to process incoming image pixels as a continuous stream and generate valid 3×3 pixel windows without storing the entire image in memory.

The implemented module uses two line buffers and horizontal shift registers to construct sliding windows. It was also integrated with the input noise filtering module to verify compatibility with the upstream processing stage.

## 2. 3×3 Sliding Window RTL Design

The main RTL module was implemented in:

`rtl/line_window_3x3.v`

The module provides the following functionality:

- Parameterized image width through the `IMAGE_WIDTH` parameter.
- Two line buffers for storing previous image rows.
- Horizontal shift registers for generating 3×3 pixel windows.
- Synchronous reset functionality.
- `valid_in` input control to process incoming pixels.
- `valid_out` signal to indicate when a complete 3×3 window is available.
- Support for intermittent input streams with idle cycles.

### 2.1 Line Buffer Architecture

Two line buffers are used to retain pixel information from the previous two image rows.

For each incoming pixel, the module updates the line buffers and shifts the pixel values through the horizontal window registers.

The resulting 3×3 window is represented by nine output signals:

- First row: `p11`, `p12`, `p13`
- Second row: `p21`, `p22`, `p23`
- Third row: `p31`, `p32`, `p33`

A valid window is generated only after at least three rows and three columns of pixel data have been received.

This approach enables streaming-based image processing without requiring full-frame storage.

## 3. Input Noise Filter Integration

The sliding window module was integrated with the `input_noise_ctrl` module developed by another team member.

The integrated processing flow is:

```text
Input Pixel Stream
        |
        v
Input Noise Filter
        |
        v
3×3 Sliding Window
        |
        v
Window Pixel Outputs
```

The integration test verifies that filtered pixels are correctly transferred to the sliding window module.

A noisy 5×5 test image was used. The image contained a single high-intensity pixel (255), while the remaining pixels had an intensity value of 100.

The integrated test verified that the noise filter output was correctly processed by the sliding window module.

## 4. Verification and Test Results

The RTL implementation was tested using Icarus Verilog.

### 4.1 Standalone Sliding Window Tests

Two image dimensions were tested:

| Image Size | Expected Windows | Actual Windows | Result |
|---|---:|---:|---|
| 5×5 | 9 | 9 | PASS |
| 8×5 | 18 | 18 | PASS |

The expected number of windows was calculated using:

\[
N=(W-2)\times(H-2)
\]

where:

- \(W\) is the image width.
- \(H\) is the image height.

### 4.2 Intermittent Input Verification

The design was also tested with idle cycles inserted into the input pixel stream.

The module correctly maintained its internal state during invalid input cycles and continued processing when valid data resumed.

The 8×5 test generated all 18 expected windows successfully.

### 4.3 Integrated Verification

The integrated test used a 5×5 noisy image and combined the noise filter with the sliding window module.

| Verification Metric | Result |
|---|---:|
| Expected windows | 9 |
| Actual windows | 9 |
| Value mismatches | 0 |
| Simulation status | PASS |

All generated window values matched the expected filtered pixel values for this test case.

## 5. Python Reference Simulation

A Python reference simulation was developed in:

`sim/streamedge_sim.py`

The Python implementation includes:

- Median-of-three noise filtering.
- Pixel stream processing.
- 3×3 sliding window generation.
- Window count verification.
- Filtered image generation.

Pillow was used for image loading, processing and saving.

Test images were prepared using:

`sim/prepare_inputs.py`

The reference simulation was used to inspect expected filtering and window-generation behavior alongside the RTL simulations.

## 6. Visualization

A GIF visualization was generated to demonstrate how the 3×3 window moves across an image.

File:

`docs/3x3_window_sliding.gif`

The animation illustrates the horizontal and vertical movement of the sliding window and helps explain the relationship between incoming pixels and generated windows.

![3x3 Sliding Window Visualization](3x3_window_sliding.gif)

## 7. Files Added or Updated

| File | Description |
|---|---|
| `rtl/line_window_3x3.v` | Parameterized 3×3 sliding window RTL implementation |
| `sim/window_tb.v` | Standalone Verilog testbench |
| `sim/streamedge_integration_tb.v` | Noise filter and sliding window integration testbench |
| `sim/streamedge_sim.py` | Python reference simulation |
| `sim/generate_window_gif.py` | Sliding window GIF generation script |
| `docs/3x3_window_sliding.gif` | 3×3 window movement visualization |
| `README.md` | Updated project documentation |

## 8. Tools and Technologies

- Verilog HDL
- Icarus Verilog
- VVP Simulator
- Python
- Pillow
- Visual Studio Code
- Git and GitHub

## 9. Conclusion

The 3×3 sliding window module was implemented, simulated and integrated with the input noise filtering stage.

Standalone tests verified the expected window generation for 5×5 and 8×5 images. Additional tests confirmed correct behavior during intermittent input cycles.

The integrated 5×5 noisy image test generated all nine expected windows with zero value mismatches.

The implementation and supporting documentation were committed and pushed to the following GitHub branch:

`ceyda-window-3x3`

The contribution is ready for team review and integration into the overall StreamEdge project.