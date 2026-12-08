# Pixel Input Stream, Noise Prefilter, and Control

## Input data

`sim/prepare_inputs.py` creates two 5×5 grayscale test images.
Every pixel in `flat.png` has an intensity of 100. In `noisy.png`,
the center pixel has an intensity of 255 and the other 24 pixels
have an intensity of 100.

The script reads each image from left to right, one row at a time,
starting with the top row. It writes one 8-bit pixel per line to
`flat.mem` or `noisy.mem` as a two-digit hexadecimal value.
`64` represents decimal 100, and `FF` represents decimal 255.
The center pixel is the 13th pixel in the input stream.

## Input and output behavior

`rtl/input_noise_ctrl.v` samples `valid_in` on each rising edge of
`clk` while reset is inactive.

- When `valid_in` is high, the module accepts `pixel_in` and advances
  the column counter.
- When `valid_in` is low, the column counter and pixel history hold
  their values. After that clock edge, `valid_out` is low.
- The module passes the first two pixels of each row through unchanged.
- Starting with the third pixel, the filter takes the median of the
  current pixel and the two preceding accepted pixels in the same row.
  It stores the result in `pixel_out`.

The next stage accepts `pixel_out` only when `valid_out` is high.

## Reset and first valid output

The testbench uses a 10 ns clock period. Reset is active high and
synchronous with the rising edge of `clk`.

| Time | Observed behavior |
|---|---|
| 5 ns | At the first rising edge, reset clears the outputs. `valid_out` becomes 0 and `pixel_out` becomes `00`. |
| 20 ns | The testbench releases reset. |
| 30 ns | The testbench sets `pixel_in` to `64` and raises `valid_in`. |
| 35 ns | The module accepts the first pixel on the rising edge. `pixel_out` becomes `64` and `valid_out` becomes 1. |

The 5 ns interval in this test is the time between the falling edge,
when the testbench applies the input, and the next rising edge, when
the module accepts it. The first output is valid immediately after
that rising edge.

![Reset and first valid output](startup_valid_waveform.png)

## Noise filter verification

At 420 ns, the testbench changes `pixel_in` to `FF`. The module
accepts this pixel on the rising edge at 425 ns. The three samples
are 100, 100, and 255, so their median is 100.

At the waveform marker near 427 ns, `pixel_in` is `FF`, `pixel_out`
is `64`, and `valid_out` is high. The isolated bright pixel has been
filtered out.

![Median filter response to an isolated bright pixel](noise_filter_waveform.png)

## Interface to the next stage

The 3×3 window module should advance only when `valid_out` from the
input module is high. This keeps gaps in the input stream from
shifting the window.

The 35 ns measurement applies to the first valid output of the
input module in this test. A complete 3×3 window requires samples
from three rows. The timing of the first valid Sobel result will
be measured after the window and pipeline stages are connected.

## Test results

`sim/input_noise_tb.v` verified the uniform image, the image with an
isolated bright pixel, a gap in `valid_in`, and the transition to a
new row. The simulation reported `ALL TESTS PASSED`.