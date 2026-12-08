"""Build the mod's BG2:EE portraits from the source artwork.

Usage:
    python3 tools/make_portraits.py                      # every portrait below
    python3 tools/make_portraits.py STEM [STEM ...]      # only these, e.g. RA#ROD
    python3 tools/make_portraits.py source.png [output_dir]
        # one source with Roderick's crops (the original interface)

Defaults: sources as listed in SOURCES, output in RA_Roderick/portraits/.
Requires Pillow (pip install Pillow).

Output per stem (24-bit uncompressed BMP, the format the games read):
    <STEM>L.bmp  210x330  large  - character record, inventory, EE dialogue
    <STEM>M.bmp  169x266  medium - character generation / selection screens
    <STEM>S.bmp   54x84   small  - party sidebar

    RA#ROD    Roderick.png                 Roderick Ashford

The image is cropped to each target's aspect ratio, never stretched. The
crop boxes are given as fractions of the source so a new source image of a
different size can reuse them; adjust them if the face moves.
"""

import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "RA_Roderick" / "portraits"

SIZES = {"L": (210, 330), "M": (169, 266), "S": (54, 84)}

# Per size: crop centre x (fraction of width), crop height (fraction of
# source height), crop top (fraction of source height).
RODERICK_CROPS = {
    "L": (0.48, 1.00, 0.00),
    "M": (0.48, 1.00, 0.00),
    # Small: tighter crop so the face stays readable, from crown to chin.
    "S": (0.46, 0.62, 0.00),
}

# stem, source (relative to the repository root), crops per size. The source
# is a 1024x1536 head-and-shoulders painting.
SOURCES = [
    ("RA#ROD", "Roderick.png", RODERICK_CROPS),
]


def crop_box(src_w, src_h, size, centre_x, height_frac, top_frac):
    """Largest box of the target aspect ratio inside the requested region."""
    aspect = size[0] / size[1]
    h = round(src_h * height_frac)
    w = round(h * aspect)
    if w > src_w:  # source too narrow: use full width, shrink height
        w = src_w
        h = round(w / aspect)
    left = round(src_w * centre_x - w / 2)
    left = max(0, min(left, src_w - w))
    top = max(0, min(round(src_h * top_frac), src_h - h))
    return left, top, left + w, top + h


def build(stem, src, crops, out):
    out.mkdir(parents=True, exist_ok=True)
    image = Image.open(src).convert("RGB")
    for suffix, size in SIZES.items():
        name = f"{stem}{suffix}"
        if len(name) > 8:
            sys.exit(f"{name}: resource names are at most 8 characters")
        box = crop_box(image.width, image.height, size, *crops[suffix])
        portrait = image.crop(box).resize(size, Image.Resampling.LANCZOS)
        target = out / f"{name}.bmp"
        portrait.save(target, format="BMP")  # 24-bit, uncompressed
        print(f"{target.name}: {size[0]}x{size[1]} from crop {box}")


def main():
    args = sys.argv[1:]
    stems = {stem: (src, crops) for stem, src, crops in SOURCES}
    if args and args[0].lower().endswith(".png"):
        out = Path(args[1]) if len(args) > 1 else OUT
        build("RA#ROD", Path(args[0]), RODERICK_CROPS, out)
        return
    for stem in args:
        if stem not in stems:
            sys.exit(f"unknown stem {stem}; known: {' '.join(stems)}")
    for stem in args or stems:
        src, crops = stems[stem]
        build(stem, ROOT / src, crops, OUT)


if __name__ == "__main__":
    main()
