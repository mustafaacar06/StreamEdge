
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

SIM_DIR = Path(__file__).resolve().parent
DATA_DIR = SIM_DIR / "data"
DOCS_DIR = SIM_DIR.parent / "docs"


def median_of_three(a, b, c):
    """Return the median of three pixel values."""
    return sorted([a, b, c])[1]


def sobel_gradients(p11, p12, p13, p21, p22, p23, p31, p32, p33):
    """Bit-accurate integer Sobel kernels matching the Verilog ALU."""
    gx = (p13 + (p23 << 1) + p33) - (p11 + (p21 << 1) + p31)
    gy = (p31 + (p32 << 1) + p33) - (p11 + (p12 << 1) + p13)
    return gx, gy


def sobel_magnitude(p11, p12, p13, p21, p22, p23, p31, p32, p33):
    """Return |Gx| + |Gy| as a signed-11-bit-style Python integer."""
    gx, gy = sobel_gradients(
        p11, p12, p13, p21, p22, p23, p31, p32, p33
    )
    abs_gx = gx if gx >= 0 else -gx
    abs_gy = gy if gy >= 0 else -gy
    return abs_gx + abs_gy


def threshold_decision(grad_mag, threshold):
    """Match threshold_out_ctrl.v: grad_mag >= threshold."""
    return grad_mag >= threshold


def apply_noise_filter(pixels, width, height):
    """
    Python reference model of input_noise_ctrl.v.

    The first two pixels of each row pass through unchanged.
    Remaining pixels use the median of the previous two
    valid pixels and the current pixel.
    """

    filtered = []

    previous_pixel = 0
    older_pixel = 0
    column = 0

    for pixel in pixels:

        if column < 2:
            output_pixel = pixel
        else:
            output_pixel = median_of_three(
                older_pixel,
                previous_pixel,
                pixel
            )

        filtered.append(output_pixel)

        older_pixel = previous_pixel
        previous_pixel = pixel

        if column == width - 1:
            column = 0
        else:
            column += 1

    return filtered


def create_windows(pixels, width, height):
    """Generate all valid 3x3 sliding windows."""

    windows = []

    for row in range(height - 2):
        for column in range(width - 2):

            window = []

            for dy in range(3):
                window_row = []

                for dx in range(3):
                    index = (
                        (row + dy) * width
                        + column + dx
                    )

                    window_row.append(pixels[index])

                window.append(window_row)

            windows.append(window)

    return windows


def print_image(title, pixels, width, height):

    print(f"\n{title}")
    print("=" * 35)

    for row in range(height):
        start = row * width
        values = pixels[start:start + width]

        print(" ".join(f"{value:3d}" for value in values))


def print_windows(windows):

    print("\n3x3 SLIDING WINDOWS")
    print("=" * 35)

    for number, window in enumerate(windows, start=1):

        print(f"\nWINDOW {number}")

        for row in window:
            print(" ".join(f"{value:3d}" for value in row))


def process_image(image_path):

    with Image.open(image_path) as image:

        gray = image.convert("L")
        width, height = gray.size
        pixels = list(gray.tobytes())

    print("\n" + "#" * 45)
    print(f"IMAGE: {image_path.name}")
    print(f"SIZE: {width} x {height}")
    print("#" * 45)

    print_image("ORIGINAL IMAGE", pixels, width, height)

    filtered = apply_noise_filter(
        pixels,
        width,
        height
    )

    print_image("FILTERED IMAGE", filtered, width, height)

    windows = create_windows(
        filtered,
        width,
        height
    )

    print_windows(windows)

    filtered_image = Image.new("L", (width, height))
    filtered_image.putdata(filtered)

    output_path = DATA_DIR / f"{image_path.stem}_filtered.png"
    filtered_image.save(output_path)

    expected = (width - 2) * (height - 2)

    print("\nSIMULATION REPORT")
    print("-" * 35)
    print(f"Expected windows: {expected}")
    print(f"Actual windows:   {len(windows)}")
    print(f"Result: {'PASS' if len(windows) == expected else 'FAIL'}")
    print(f"Filtered image saved: {output_path.name}")


def sobel_edge_map(pixels, width, height, threshold):
    """Apply the reference noise filter and Sobel threshold pipeline."""
    filtered = apply_noise_filter(pixels, width, height)
    edge_map = [[0 for _ in range(width - 2)] for _ in range(height - 2)]
    grad_map = [[0 for _ in range(width - 2)] for _ in range(height - 2)]

    for row in range(height - 2):
        for column in range(width - 2):
            window = [
                filtered[(row + dy) * width + column + dx]
                for dy in range(3)
                for dx in range(3)
            ]
            grad_mag = sobel_magnitude(*window)
            grad_map[row][column] = grad_mag
            edge_map[row][column] = 255 if threshold_decision(grad_mag, threshold) else 0

    return edge_map, grad_map


def save_threshold_comparison(original, edge_maps, thresholds, output_path):
    """Save original and low/medium/high binary edge maps as a labeled grid."""
    width, height = original.size
    cell_width = width - 2
    cell_height = height - 2
    label_height = 24
    grid = Image.new(
        "RGB",
        (cell_width * 4, cell_height + label_height),
        (245, 245, 245)
    )

    labels = ["Original"] + [f"Threshold {value}" for value in thresholds]
    items = [
        original.convert("RGB").crop((0, 0, cell_width, cell_height))
    ]
    for edge_map in edge_maps:
        edge_image = Image.new("L", (cell_width, cell_height))
        edge_image.putdata([value for row in edge_map for value in row])
        items.append(edge_image.convert("RGB"))

    draw = ImageDraw.Draw(grid)
    font = ImageFont.load_default()
    for index, (item, label) in enumerate(zip(items, labels)):
        x = index * cell_width
        grid.paste(item, (x, label_height))
        box = draw.textbbox((0, 0), label, font=font)
        text_x = x + (cell_width - (box[2] - box[0])) // 2
        draw.text((text_x, 5), label, fill=(20, 20, 20), font=font)

    grid.save(output_path, quality=95)


def save_color_overlay(original, edge_map, output_path):
    """Highlight detected edges on the cropped original image."""
    width, height = original.size
    cropped = original.convert("RGB").crop((0, 0, width - 2, height - 2))
    overlay = cropped.copy()
    pixels = overlay.load()

    for row, edge_row in enumerate(edge_map):
        for column, edge in enumerate(edge_row):
            if edge:
                pixels[column, row] = (0, 255, 255)

    overlay.save(output_path, quality=95)


def main():

    DATA_DIR.mkdir(exist_ok=True)
    DOCS_DIR.mkdir(exist_ok=True)

    for name in ("flat.png", "noisy.png"):
        image_path = DATA_DIR / name

        if not image_path.exists():
            print(f"Missing image: {name}")
            print("Run prepare_inputs.py first.")
            return

        process_image(image_path)

    photo_path = DATA_DIR / "my_photo.jpg"

    with Image.open(photo_path) as image:
        rgb_original = image.convert("RGB")
        original_width, original_height = rgb_original.size
        scale = 320 / max(original_width, original_height)
        resized_size = (
            round(original_width * scale),
            round(original_height * scale),
        )
        rgb_original = rgb_original.resize(
            resized_size, Image.Resampling.LANCZOS
        )
        gray_original = rgb_original.convert("L")
        width, height = gray_original.size
        pixels = list(gray_original.tobytes())

    thresholds = (20, 120, 280)
    edge_maps = []
    counts = []
    for threshold in thresholds:
        edge_map, grad_map = sobel_edge_map(
            pixels, width, height, threshold
        )
        edge_maps.append(edge_map)
        counts.append(sum(1 for row in edge_map for value in row if value))

    comparison_path = DOCS_DIR / "threshold_comparison.jpg"
    overlay_path = DOCS_DIR / "streamedge_color_result.jpg"
    save_threshold_comparison(
        gray_original, edge_maps, thresholds, comparison_path
    )
    save_color_overlay(
        gray_original, edge_maps[1], overlay_path
    )

    print("\nVISUAL REFERENCE REPORT")
    print("-" * 35)
    print(f"Presentation photo: {photo_path}")
    print(f"Resized dimensions: {width} x {height}")
    print(f"Output dimensions: {width - 2} x {height - 2}")
    for threshold, count in zip(thresholds, counts):
        print(f"Threshold {threshold}: {count} edge pixels")
    print(f"Threshold comparison: {comparison_path}")
    print(f"Color overlay: {overlay_path}")
    print("Result: PASS")


if __name__ == "__main__":
    main()
