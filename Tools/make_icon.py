#!/usr/bin/env python3
"""Generates the Lid Sleep Switch app icon.

Draws a 1024x1024 master at 4x supersampling with Pillow, writes every size
required by `iconutil`, and packs them into an `.icns`.

The generated `Assets/AppIcon.icns` is committed to the repository, so this
script is only needed when the artwork changes (it requires Pillow).

Usage:
    python3 Tools/make_icon.py [--icns Assets/AppIcon.icns] [--preview docs/images/app-icon.png]
"""

from __future__ import annotations

import argparse
import os
import subprocess
import tempfile

from PIL import Image, ImageDraw, ImageFilter

SUPERSAMPLE = 4
BASE_SIZE = 1024
CANVAS = BASE_SIZE * SUPERSAMPLE
ICONSET_SIZES = [
    (16, 1),
    (16, 2),
    (32, 1),
    (32, 2),
    (128, 1),
    (128, 2),
    (256, 1),
    (256, 2),
    (512, 1),
    (512, 2),
]


def scaled(*values: float) -> list[float]:
    return [v * SUPERSAMPLE for v in values]


def rounded_gradient(size: int, top: tuple[int, int, int], bottom: tuple[int, int, int], radius: int):
    gradient = Image.new("RGB", (1, size))
    for y in range(size):
        ratio = y / (size - 1)
        gradient.putpixel(
            (0, y),
            tuple(round(top[i] + (bottom[i] - top[i]) * ratio) for i in range(3)),
        )
    gradient = gradient.resize((size, size), Image.BILINEAR)

    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, size - 1, size - 1], radius=radius, fill=255
    )
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.paste(gradient, (0, 0), mask)
    return canvas, mask


def draw_master() -> Image.Image:
    canvas, mask = rounded_gradient(CANVAS, (52, 64, 96), (13, 20, 34), 232 * SUPERSAMPLE)

    # Warm glow behind the moon on the screen.
    glow = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse(scaled(300, 250, 724, 674), fill=(245, 208, 106, 70))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=26 * SUPERSAMPLE))
    canvas = Image.alpha_composite(canvas, glow)

    draw = ImageDraw.Draw(canvas)

    # Laptop screen.
    draw.rounded_rectangle(
        scaled(268, 222, 756, 622), radius=34 * SUPERSAMPLE, fill=(226, 233, 246, 255)
    )
    draw.rounded_rectangle(
        scaled(288, 242, 736, 602), radius=22 * SUPERSAMPLE, fill=(11, 18, 32, 255)
    )

    # Crescent moon: a full moon with the screen colour punched out of it.
    draw.ellipse(scaled(438, 318, 674, 554), fill=(246, 211, 112, 255))
    draw.ellipse(scaled(520, 292, 742, 514), fill=(11, 18, 32, 255))

    # Laptop base.
    draw.rounded_rectangle(
        scaled(158, 650, 866, 716), radius=30 * SUPERSAMPLE, fill=(226, 233, 246, 255)
    )
    draw.rounded_rectangle(
        scaled(158, 650, 866, 672), radius=26 * SUPERSAMPLE, fill=(250, 252, 255, 255)
    )
    draw.rounded_rectangle(
        scaled(452, 680, 572, 704), radius=10 * SUPERSAMPLE, fill=(160, 172, 194, 255)
    )

    result = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    result.paste(canvas, (0, 0), mask)

    # Subtle rim light so the icon does not look flat.
    highlight = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    ImageDraw.Draw(highlight).rounded_rectangle(
        [2 * SUPERSAMPLE, 2 * SUPERSAMPLE, CANVAS - 1 - 2 * SUPERSAMPLE, CANVAS - 1 - 2 * SUPERSAMPLE],
        radius=230 * SUPERSAMPLE,
        outline=(255, 255, 255, 46),
        width=3 * SUPERSAMPLE,
    )
    result = Image.alpha_composite(result, highlight)

    return result.resize((BASE_SIZE, BASE_SIZE), Image.LANCZOS)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--icns", default="Assets/AppIcon.icns", help="output .icns path")
    parser.add_argument(
        "--preview", default="docs/images/app-icon.png", help="output 1024px PNG preview"
    )
    args = parser.parse_args()

    master = draw_master()

    for path in (args.icns, args.preview):
        os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)

    with tempfile.TemporaryDirectory() as work_dir:
        iconset = os.path.join(work_dir, "AppIcon.iconset")
        os.makedirs(iconset)
        for logical, scale in ICONSET_SIZES:
            pixels = logical * scale
            suffix = "@2x" if scale == 2 else ""
            name = f"icon_{logical}x{logical}{suffix}.png"
            master.resize((pixels, pixels), Image.LANCZOS).save(os.path.join(iconset, name))
        subprocess.run(["/usr/bin/iconutil", "-c", "icns", iconset, "-o", args.icns], check=True)

    master.save(args.preview)
    print(f"wrote {args.icns}")
    print(f"wrote {args.preview}")


if __name__ == "__main__":
    main()
