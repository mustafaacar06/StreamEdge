
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
DOCS_DIR = ROOT_DIR / "docs"

WIDTH = 800
HEIGHT = 650
CELL_SIZE = 85
GRID_X = 180
GRID_Y = 150

BACKGROUND = (248, 250, 249)
GRID_COLOR = (190, 200, 195)
HIGHLIGHT = (22, 132, 91)
HIGHLIGHT_BG = (205, 240, 222)
TEXT_COLOR = (35, 50, 43)


def load_font(size):
    font_path = "/System/Library/Fonts/Supplemental/Arial.ttf"

    try:
        return ImageFont.truetype(font_path, size)
    except OSError:
        return ImageFont.load_default()


TITLE_FONT = load_font(34)
SUBTITLE_FONT = load_font(21)
CELL_FONT = load_font(25)


def create_frame(window_row, window_col):
    image = Image.new(
        "RGB",
        (WIDTH, HEIGHT),
        BACKGROUND
    )

    draw = ImageDraw.Draw(image)

    # Title
    draw.text(
        (WIDTH // 2, 45),
        "3x3 SLIDING WINDOW",
        fill=TEXT_COLOR,
        font=TITLE_FONT,
        anchor="mm"
    )

    # Current position
    draw.text(
        (WIDTH // 2, 95),
        f"Window position: Row {window_row + 1}, Column {window_col + 1}",
        fill=TEXT_COLOR,
        font=SUBTITLE_FONT,
        anchor="mm"
    )

    # Draw 5x5 pixel grid
    for row in range(5):
        for col in range(5):

            x1 = GRID_X + col * CELL_SIZE
            y1 = GRID_Y + row * CELL_SIZE
            x2 = x1 + CELL_SIZE
            y2 = y1 + CELL_SIZE

            inside_window = (
                window_row <= row < window_row + 3
                and window_col <= col < window_col + 3
            )

            fill_color = (
                HIGHLIGHT_BG
                if inside_window
                else (255, 255, 255)
            )

            draw.rectangle(
                (x1, y1, x2, y2),
                fill=fill_color,
                outline=GRID_COLOR,
                width=2
            )

            pixel_number = row * 5 + col + 1

            draw.text(
                ((x1 + x2) // 2, (y1 + y2) // 2),
                str(pixel_number),
                fill=TEXT_COLOR,
                font=CELL_FONT,
                anchor="mm"
            )

    # Highlight the complete 3x3 window
    x1 = GRID_X + window_col * CELL_SIZE
    y1 = GRID_Y + window_row * CELL_SIZE
    x2 = x1 + 3 * CELL_SIZE
    y2 = y1 + 3 * CELL_SIZE

    draw.rectangle(
        (x1, y1, x2, y2),
        outline=HIGHLIGHT,
        width=6
    )

    # Footer
    window_number = window_row * 3 + window_col + 1

    draw.text(
        (WIDTH // 2, 610),
        f"Window {window_number} / 9",
        fill=HIGHLIGHT,
        font=SUBTITLE_FONT,
        anchor="mm"
    )

    return image


def main():
    DOCS_DIR.mkdir(exist_ok=True)

    frames = []

    # Move the 3x3 window across all 9 positions
    for row in range(3):
        for col in range(3):
            frames.append(create_frame(row, col))

    output_path = DOCS_DIR / "3x3_window_sliding.gif"

    frames[0].save(
        output_path,
        save_all=True,
        append_images=frames[1:],
        duration=800,
        loop=0,
        optimize=False
    )

    print("GIF successfully created!")
    print(f"Output: {output_path}")
    print(f"Total frames: {len(frames)}")


if __name__ == "__main__":
    main()
