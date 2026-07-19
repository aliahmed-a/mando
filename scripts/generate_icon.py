"""Generates the app launcher icon (flat + adaptive foreground) from the
app's teal brand color and an "M" monogram. Run with `python scripts/generate_icon.py`.
Requires Pillow (`pip install Pillow`). Not part of the app build itself —
output PNGs are committed to assets/icon/ and consumed by flutter_launcher_icons.
"""

from PIL import Image, ImageDraw, ImageFont

TEAL600 = (15, 110, 86, 255)  # #0F6E56 — AppTheme.teal600
WHITE = (255, 255, 255, 255)
FONT_PATH = "C:/Windows/Fonts/segoeuib.ttf"
SIZE = 1024


def draw_monogram(size: int, background, font_size_ratio: float, y_offset_ratio: float = 0.0) -> Image.Image:
    img = Image.new("RGBA", (size, size), background)
    draw = ImageDraw.Draw(img)
    font = ImageFont.truetype(FONT_PATH, int(size * font_size_ratio))
    text = "M"
    bbox = draw.textbbox((0, 0), text, font=font)
    w, h = bbox[2] - bbox[0], bbox[3] - bbox[1]
    x = (size - w) / 2 - bbox[0]
    y = (size - h) / 2 - bbox[1] + size * y_offset_ratio
    draw.text((x, y), text, font=font, fill=WHITE)
    return img


if __name__ == "__main__":
    # Flat icon: full-bleed teal background, used for iOS / legacy Android / Play listing.
    flat = draw_monogram(SIZE, TEAL600, font_size_ratio=0.62, y_offset_ratio=-0.02)
    flat.convert("RGB").save("assets/icon/icon.png")

    # Adaptive foreground: transparent background, glyph kept within the ~66% safe zone
    # so it isn't clipped by circular/squircle/rounded-square launcher masks.
    foreground = draw_monogram(SIZE, (0, 0, 0, 0), font_size_ratio=0.40, y_offset_ratio=-0.01)
    foreground.save("assets/icon/icon_foreground.png")

    print("Wrote assets/icon/icon.png and assets/icon/icon_foreground.png")
