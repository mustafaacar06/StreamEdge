from pathlib import Path
from PIL import Image

SIM_DIR = Path(__file__).resolve().parent
DATA_DIR = SIM_DIR / "data"


def create_test_images():
    DATA_DIR.mkdir(exist_ok=True)

    flat = Image.new("L", (5, 5), color=100)
    flat.save(DATA_DIR / "flat.png")

    noisy = flat.copy()
    noisy.putpixel((2, 2), 255)
    noisy.save(DATA_DIR / "noisy.png")


def prepare_pixel_stream(image_path):
    with Image.open(image_path) as image:
        gray = image.convert("L")
        width, height = gray.size
        pixels = list(gray.tobytes())

    mem_path = image_path.with_suffix(".mem")
    with mem_path.open("w", encoding="ascii") as mem_file:
        for pixel in pixels:
            mem_file.write(f"{pixel:02X}\n")

    print(f"\n{image_path.name} -> {mem_path.name}")
    print(f"Size: {width} x {height} | Pixels: {len(pixels)}")

    for start in range(0, len(pixels), width):
        row = pixels[start:start + width]
        print(" ".join(f"{pixel:3d}" for pixel in row))


def main():
    create_test_images()

    for name in ("flat.png", "noisy.png"):
        prepare_pixel_stream(DATA_DIR / name)


if __name__ == "__main__":
    main()