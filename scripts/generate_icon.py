"""Generates the app launcher icon: a white location-pin mark (echoing the
app's "Start Visit" action) on a diagonal teal gradient. Produces three PNGs
under assets/icon/, consumed by flutter_launcher_icons (see
flutter_launcher_icons.yaml):

  icon_background.png  — full-bleed gradient, used as the adaptive icon's
                          background layer (and composited into icon.png)
  icon_foreground.png  — transparent, pin only, sized within the adaptive
                          icon's ~66% safe zone so it isn't clipped by
                          circular/squircle/rounded-square launcher masks
  icon.png             — background + foreground flattened, used for iOS
                          and legacy (pre-Android-8) launchers

Run with `python scripts/generate_icon.py` (requires `pip install Pillow numpy`).
Not part of the Flutter build itself — regenerate and re-run
`dart run flutter_launcher_icons` whenever the source design changes.
"""

import numpy as np
from PIL import Image, ImageDraw

TEAL600 = (15, 110, 86)  # #0F6E56 — AppTheme.teal600
TEAL800 = (8, 80, 65)  # #085041 — AppTheme.teal800
WHITE = (255, 255, 255, 255)
SIZE = 1024
SS = 4  # supersampling factor for smooth (anti-aliased) pin edges


def gradient_background(size: int, top_left, bottom_right) -> Image.Image:
    """Diagonal linear gradient from top_left to bottom_right, as an opaque RGB image."""
    t = np.linspace(0, 1, size)
    # Diagonal blend: distance along the top-left -> bottom-right axis for each pixel.
    grid = (t[:, None] + t[None, :]) / 2
    channels = [
        (top_left[c] + (bottom_right[c] - top_left[c]) * grid).astype(np.uint8) for c in range(3)
    ]
    arr = np.stack(channels, axis=-1)
    return Image.fromarray(arr, mode="RGB")


def pin_mask(size: int, cx: float, cy_head: float, radius: float, apex_y: float) -> Image.Image:
    """A white pin/teardrop silhouette (circle head + triangular point) on transparent."""
    big = size * SS
    scale = SS
    img = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    cx_, cy_, r_, apex_ = cx * scale, cy_head * scale, radius * scale, apex_y * scale
    draw.ellipse([cx_ - r_, cy_ - r_, cx_ + r_, cy_ + r_], fill=WHITE)
    draw.polygon([(cx_ - r_, cy_), (cx_ + r_, cy_), (cx_, apex_)], fill=WHITE)
    return img.resize((size, size), Image.LANCZOS)


if __name__ == "__main__":
    background = gradient_background(SIZE, TEAL600, TEAL800)
    background.save("assets/icon/icon_background.png")

    # Adaptive foreground: pin kept comfortably inside the safe zone.
    foreground = pin_mask(SIZE, cx=512, cy_head=440, radius=150, apex_y=720)
    foreground.save("assets/icon/icon_foreground.png")

    # Flat icon: background + a slightly larger pin, flattened for iOS/legacy Android.
    flat_pin = pin_mask(SIZE, cx=512, cy_head=410, radius=195, apex_y=800)
    flat = background.convert("RGBA")
    flat.alpha_composite(flat_pin)
    flat.convert("RGB").save("assets/icon/icon.png")

    print("Wrote assets/icon/icon_background.png, icon_foreground.png, icon.png")
