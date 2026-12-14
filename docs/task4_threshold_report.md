# Task 4: Dynamic Thresholding and End-to-End Verification

## Stage 4 Interface

`rtl/threshold_out_ctrl.v` is a synchronous, active-high reset stage with these
signals:

| Port | Width | Function |
|---|---:|---|
| `clk` | 1 | System clock |
| `rst` | 1 | Active-high synchronous reset |
| `valid_in` | 1 | From `sobel_alu_pipelined.valid_out` |
| `grad_mag` | 11 bits | Unsigned Manhattan gradient magnitude |
| `threshold_in` | 11 bits | Runtime-selected edge threshold |
| `valid_out` | 1 | One-cycle-delayed `valid_in` |
| `edge_out` | 1 | `1` when `grad_mag >= threshold_in` |
| `edge_pixel` | 8 bits | `255` for an edge and `0` otherwise |

On reset, all outputs are cleared. With `valid_in = 0`, `valid_out` is cleared
and the threshold decision and pixel hold their registered values. With
`valid_in = 1`, the decision and pixel are updated and `valid_out` is
registered for the following cycle.

## 11-Bit Width Rationale

Each Sobel kernel value is 8 bits. A Sobel component can contain signed
values up to approximately 1020 from the 3-tap sum and center tap shifted
left by one. Each absolute component therefore needs 11 signed bits. The
Manhattan sum of the horizontal and vertical components is
`|Gx| + |Gy|`, with a worst-case value of 2040. An 11-bit unsigned register
can represent 0 through 2047, so it covers all valid magnitudes with no
overflow. Threshold values 20, 120, and 280 also fit comfortably.

## End-to-End Pipeline Latency

The pipeline latency, measured from the cycle containing the first
`valid_in = 1` pixel to the cycle containing the first threshold
`valid_out = 1`, is:

```text
Stage 1 noise valid delay:                    1 cycle
Stage 2 line-window startup:              2W + 3 cycles
Stage 3 three Sobel pipeline registers:       3 cycles
Stage 4 threshold valid register:             1 cycle
Total:                                   2W + 8 cycles
```

For an image width `W = 16`, the expected latency is 40 clock cycles.
The integration testbench counts the first input-valid cycle as cycle one, so
the reported cycle count is `first_output_cycle - first_valid_cycle + 1`.
It resets both datapath and validity state, sends a continuous pixel stream,
and measures through the first threshold-valid cycle.

## Threshold Comparison

The Python and RTL models use the same Sobel Manhattan calculation:

```text
Gx = (p13 + (p23 << 1) + p33) - (p11 + (p21 << 1) + p31)
Gy = (p31 + (p32 << 1) + p33) - (p11 + (p12 << 1) + p13)
magnitude = |Gx| + |Gy|
edge = magnitude >= threshold_in
```

The generated `threshold_comparison.jpg` uses `sim/data/my_photo.jpg`, resized
proportionally with LANCZOS so its longest dimension is 320 pixels. The
resulting 320 x 174 photo is cropped to 318 x 172 to align with each
one-pixel-per-output edge map in the comparison:

- **Threshold 20:** 36,193 edge pixels; the low threshold includes fine
  texture and weak gradients.
- **Threshold 120:** 5,460 edge pixels; the medium threshold retains prominent
  boundaries while suppressing much of the fine texture.
- **Threshold 280:** 2,095 edge pixels; the high threshold retains fewer,
  stronger boundaries.

`streamedge_color_result.jpg` uses the medium threshold (120) and overlays
detected edge pixels in cyan on the original image. The edge map dimensions
are `(W-2) x (H-2)` (318 x 172 for this photo), and it is aligned with the
correspondingly cropped original image.
