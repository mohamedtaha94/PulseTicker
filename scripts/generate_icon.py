"""Generates PulseTicker's app icon and splash logo from the design's own
tokens (dark ground #161514, rise accent #62c5ee) — run once via
`python scripts/generate_icon.py`, not part of the build.
"""
from PIL import Image, ImageDraw
import math

BG = (22, 21, 20, 255)  # #161514
ACCENT = (98, 197, 238, 255)  # #62c5ee
TRANSPARENT = (0, 0, 0, 0)


def draw_pulse_line(draw, cx, cy, w, h, color, stroke):
    # A simple ECG-style "pulse" line: flat - spike up - spike down - flat.
    points = [
        (cx - w * 0.42, cy),
        (cx - w * 0.20, cy),
        (cx - w * 0.10, cy - h * 0.30),
        (cx - w * 0.02, cy + h * 0.30),
        (cx + w * 0.06, cy - h * 0.14),
        (cx + w * 0.20, cy),
        (cx + w * 0.42, cy),
    ]
    draw.line(points, fill=color, width=stroke, joint="curve")
    for p in (points[0], points[-1]):
        r = stroke / 2
        draw.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=color)


def make_icon(size, bg, transparent_bg=False):
    img = Image.new("RGBA", (size, size), TRANSPARENT if transparent_bg else bg)
    draw = ImageDraw.Draw(img)
    stroke = max(2, round(size * 0.055))
    draw_pulse_line(draw, size / 2, size / 2, size, size, ACCENT, stroke)
    return img


if __name__ == "__main__":
    import os

    out_dir = os.path.join(os.path.dirname(__file__), "..", "assets", "icon")
    os.makedirs(out_dir, exist_ok=True)

    make_icon(1024, BG).save(os.path.join(out_dir, "app_icon.png"))
    make_icon(1024, BG, transparent_bg=True).save(os.path.join(out_dir, "splash_logo.png"))
    print("Wrote app_icon.png and splash_logo.png")
