
from pathlib import Path
from PIL import Image

SIM_DIR = Path(__file__).resolve().parent
DATA_DIR = SIM_DIR / "data"


def median_of_three(a, b, c):
    """Return the median of three pixel values."""
    return sorted([a, b, c])[1]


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


def main():

    DATA_DIR.mkdir(exist_ok=True)

    for name in ("flat.png", "noisy.png"):

        image_path = DATA_DIR / name

        if not image_path.exists():
            print(f"Missing image: {name}")
            print("Run prepare_inputs.py first.")
            return

        process_image(image_path)


if __name__ == "__main__":
    main()
