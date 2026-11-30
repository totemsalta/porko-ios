#!/usr/bin/env python3
"""Isotipo Porko: 5 burbujas y un chanchito. El SVG original no estaba en el workspace."""

import math
from pathlib import Path

from PIL import Image, ImageDraw

NIGHT = (15, 37, 36, 255)
CREAM = (255, 249, 238, 255)
BLUSH = (255, 182, 170, 255)
SNOUT = (255, 142, 134, 255)
YELLOW = (255, 199, 54, 255)
BUBBLES = [
    (255, 111, 89, 255),
    (255, 199, 54, 255),
    (18, 201, 138, 255),
    (46, 196, 182, 255),
    (255, 180, 200, 255),
]


def draw_logo(size: int) -> Image.Image:
    image = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    center = size / 2
    orbit = size * 0.225
    radius = size * 0.145

    for index, color in enumerate(BUBBLES):
        angle = -math.pi / 2 + index * (2 * math.pi / 5)
        bubble_x = center + math.cos(angle) * orbit
        bubble_y = center + math.sin(angle) * orbit
        draw.ellipse(
            (bubble_x - radius, bubble_y - radius, bubble_x + radius, bubble_y + radius),
            fill=color,
        )
        tail = radius * 0.42
        tail_x = center + math.cos(angle) * orbit * 0.62
        tail_y = center + math.sin(angle) * orbit * 0.62
        draw.ellipse(
            (tail_x - tail, tail_y - tail, tail_x + tail, tail_y + tail),
            fill=color,
        )
        highlight = radius * 0.28
        hx = bubble_x - radius * 0.28
        hy = bubble_y - radius * 0.32
        highlight_color = (255, 255, 255, 70)
        draw.ellipse(
            (hx - highlight, hy - highlight * 0.65, hx + highlight, hy + highlight * 0.65),
            fill=highlight_color,
        )

    piggy(draw, center, center, size * 0.16)
    return image


def piggy(draw: ImageDraw.ImageDraw, cx: float, cy: float, scale: float) -> None:
    ear = scale * 0.62
    draw.ellipse((cx - scale * 1.15, cy - scale * 1.35, cx - scale * 1.15 + ear * 2, cy - scale * 1.35 + ear * 2), fill=BLUSH)
    draw.ellipse((cx + scale * 1.15 - ear * 2, cy - scale * 1.35, cx + scale * 1.15, cy - scale * 1.35 + ear * 2), fill=BLUSH)
    draw.ellipse((cx - scale * 1.35, cy - scale * 1.05, cx + scale * 1.35, cy + scale * 1.2), fill=CREAM)
    draw.rounded_rectangle(
        (cx - scale * 0.38, cy - scale * 0.72, cx + scale * 0.38, cy - scale * 0.58),
        radius=scale * 0.08,
        fill=NIGHT,
    )
    coin = scale * 0.34
    draw.ellipse((cx + scale * 0.42, cy - scale * 0.95, cx + scale * 0.42 + coin * 2, cy - scale * 0.95 + coin * 2), fill=YELLOW)
    draw.ellipse(
        (cx + scale * 0.42 + coin * 0.28, cy - scale * 0.95 + coin * 0.28, cx + scale * 0.42 + coin * 1.72, cy - scale * 0.95 + coin * 1.72),
        outline=NIGHT,
        width=max(2, int(scale * 0.06)),
    )
    eye = scale * 0.16
    for dx in (-scale * 0.38, scale * 0.38):
        draw.ellipse((cx + dx - eye, cy - scale * 0.08 - eye, cx + dx + eye, cy - scale * 0.08 + eye), fill=NIGHT)
    snout_w, snout_h = scale * 0.78, scale * 0.46
    draw.rounded_rectangle(
        (cx - snout_w / 2, cy + scale * 0.28, cx + snout_w / 2, cy + scale * 0.28 + snout_h),
        radius=snout_h / 2,
        fill=SNOUT,
    )
    nostril = scale * 0.07
    for dx in (-scale * 0.16, scale * 0.16):
        draw.ellipse(
            (cx + dx - nostril, cy + scale * 0.46, cx + dx + nostril, cy + scale * 0.46 + nostril * 2),
            fill=NIGHT,
        )


def main() -> None:
    root = Path(__file__).resolve().parents[1]
    icon_dir = root / "Porko" / "Assets.xcassets" / "AppIcon.appiconset"
    icon_dir.mkdir(parents=True, exist_ok=True)
    logo = draw_logo(1024)
    flattened = Image.new("RGBA", (1024, 1024), NIGHT)
    flattened.alpha_composite(logo)
    flattened.convert("RGB").save(icon_dir / "AppIcon.png", "PNG")
    logo.resize((256, 256), Image.Resampling.LANCZOS).save("/tmp/porko-icon-256.png")
    print(icon_dir / "AppIcon.png")


if __name__ == "__main__":
    main()
