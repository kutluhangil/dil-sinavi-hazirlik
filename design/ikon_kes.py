# /// script
# dependencies = ["pillow", "numpy"]
# ///
"""Cuts Gemini's icon pictures out of their flat magenta or green background and puts them into the app.

uv run design/ikon_kes.py <folder with the pictures>
Files named basarim_<id>.png become app/assets/badges/<id>.webp, all others app/assets/menu/<name>.webp.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ASSETS = Path(__file__).resolve().parent.parent / 'app/assets'


def cut(path: Path) -> Image.Image:
    px = np.asarray(Image.open(path).convert('RGB')).astype(float)
    corner = np.median(px[:24, :24].reshape(-1, 3), axis=0)
    r, g, b = px[..., 0], px[..., 1], px[..., 2]
    green = corner[1] > corner[0]
    spill = g - np.maximum(r, b) if green else np.minimum(r, b) - g
    full = corner[1] - max(corner[0], corner[2]) if green else min(corner[0], corner[2]) - corner[1]
    alpha = 1 - np.clip((spill - 18) / (full * .86 - 18), 0, 1)
    solid = np.maximum(alpha, .05)[..., None]
    rgb = np.clip((px - (1 - alpha[..., None]) * corner) / solid, 0, 255)
    # What is left of the background colour on the edges goes too.
    if green:
        rgb[..., 1] = np.minimum(rgb[..., 1], np.maximum(rgb[..., 0], rgb[..., 2]) + 6)
    else:
        over = np.clip(np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1], 0, None) * (alpha < .98)
        rgb[..., 0] -= over
        rgb[..., 2] -= over
    out = Image.fromarray(np.dstack([rgb, alpha * 255]).round().astype('uint8'), 'RGBA')
    ys, xs = np.where(alpha > .3)
    out = out.crop((xs.min() - 2, ys.min() - 2, xs.max() + 3, ys.max() + 3))
    side = max(out.size)
    square = Image.new('RGBA', (side, side))
    square.paste(out, ((side - out.width) // 2, (side - out.height) // 2))
    return square


if __name__ == '__main__':
    for path in sorted(Path(sys.argv[1]).glob('*.png')):
        badge = path.stem.startswith('basarim_')
        target = ASSETS / ('badges' if badge else 'menu') / f"{path.stem.removeprefix('basarim_')}.webp"
        size = 288 if badge else 132
        cut(path).resize((size, size), Image.LANCZOS).save(target, quality=90, method=6)
        print(target.relative_to(ASSETS.parent), target.stat().st_size)
