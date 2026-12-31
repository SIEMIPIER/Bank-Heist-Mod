"""Makes bin/scripts/lib/bhm_badge_art.luau from bin/scripts/bhm_images/badges.png.

The game's wanted-icon row shows one whole picture per icon, so the 2x2 badge sheet is cut into its three glyphs here
and stored as alpha masks the script turns into pictures (vise.gameui.picture_rgba). Run it again after changing badges.png:

    python tools/badge-art/make_badge_art.py            (from the repository root; needs Pillow)
    python tools/badge-art/make_badge_art.py --preview  (also writes tools/badge-art/preview.png with the script's compositing)
"""
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SHEET = os.path.join(ROOT, "bin", "scripts", "bhm_images", "badges.png")
OUT = os.path.join(ROOT, "bin", "scripts", "lib", "bhm_badge_art.luau")
SIZE = 64   # the picture (the game's own heat icons are 64x64 too)
GLYPH = 52  # the glyph's part of it, centred: the same share of the disc as the game's icons
CELLS = {"alarm": 0, "cctv": 1, "drill": 2}
HEX = "0123456789abcdef"


def masks():
    sheet = Image.open(SHEET).convert("RGBA")
    cell = sheet.width // 2
    out = {}
    for name, index in CELLS.items():
        x, y = (index % 2) * cell, (index // 2) * cell
        alpha = sheet.crop((x, y, x + cell, y + cell)).getchannel("A").resize((GLYPH, GLYPH), Image.LANCZOS)
        out[name] = "".join(HEX[(v + 8) // 17] for v in alpha.getdata())  # 4 bits a pixel
    return out


def write_luau(data):
    lines = [
        "-- bhm_badge_art.luau - the three badge glyphs of bhm_images/badges.png as alpha masks, for the game's wanted-icon row.",
        "-- Made by tools/badge-art/make_badge_art.py from badges.png; do not edit by hand.",
        "-- Each mask is " + str(GLYPH) + "x" + str(GLYPH) + " pixels, rows top to bottom, one hex digit (alpha / 17) a pixel.",
        "",
        "return {",
        "\tsize = " + str(SIZE) + ",",
        "\tglyph = " + str(GLYPH) + ",",
    ]
    for name in CELLS:
        lines.append("\t" + name + " = \"" + data[name] + "\",")
    lines.append("}")
    with open(OUT, "w", encoding="utf-8", newline="\r\n") as f:
        f.write("\n".join(lines) + "\n")


# ---------------------------------------------------------------- the same compositing as bhm.luau, for a look offline
STROKES = {  # digits on a 6 x 10 grid: polylines, the same table as in bhm.luau
    "0": [[(1, 1.6), (1, 8.4), (2.4, 9.6), (3.6, 9.6), (5, 8.4), (5, 1.6), (3.6, 0.4), (2.4, 0.4), (1, 1.6)]],
    "1": [[(1.6, 2), (3.4, 0.4), (3.4, 9.6)]],
    "2": [[(1, 2), (2.2, 0.4), (3.8, 0.4), (5, 1.8), (5, 3.4), (1, 9.6), (5.2, 9.6)]],
    "3": [[(1, 1.2), (2.2, 0.4), (3.8, 0.4), (5, 1.6), (5, 3.6), (3.8, 4.8), (2.4, 4.8)], [(3.8, 4.8), (5, 6), (5, 8.4), (3.8, 9.6), (2.2, 9.6), (1, 8.8)]],
    "4": [[(4, 9.6), (4, 0.4), (0.8, 6.8), (5.4, 6.8)]],
    "5": [[(5, 0.4), (1.2, 0.4), (1, 4.4), (3.8, 4.2), (5, 5.4), (5, 8.4), (3.8, 9.6), (2.2, 9.6), (1, 8.8)]],
    "6": [[(4.6, 0.8), (3.4, 0.4), (2.2, 0.6), (1, 2.2), (1, 8.4), (2.2, 9.6), (3.8, 9.6), (5, 8.4), (5, 6), (3.8, 4.8), (2.2, 4.8), (1, 6)]],
    "7": [[(0.8, 0.4), (5.2, 0.4), (2.4, 9.6)]],
    "8": [[(3, 4.8), (1.4, 3.8), (1.2, 1.6), (2.2, 0.4), (3.8, 0.4), (4.8, 1.6), (4.6, 3.8), (3, 4.8), (1, 6), (1, 8.4), (2.2, 9.6), (3.8, 9.6), (5, 8.4), (5, 6), (3, 4.8)]],
    "9": [[(5, 4), (3.8, 5.2), (2.2, 5.2), (1, 4), (1, 1.6), (2.2, 0.4), (3.8, 0.4), (5, 1.6), (5, 7.8), (3.8, 9.4), (2.6, 9.6), (1.4, 9.2)]],
    "-": [[(1.4, 5), (4.6, 5)]],
}


def over(px, i, r, g, b, a):
    if a <= 0:
        return
    a = min(a, 1.0)
    da = px[i + 3] / 255
    keep = da * (1 - a)
    oa = a + keep
    for c, v in ((0, r), (1, g), (2, b)):
        px[i + c] = int((v * a + px[i + c] * keep) / oa + 0.5)
    px[i + 3] = int(oa * 255 + 0.5)


def compose(data, name, text):
    """One badge picture as RGBA bytes, the way bhm.luau makes it (row_picture)."""
    px = bytearray(SIZE * SIZE * 4)
    m = data[name]
    o = (SIZE - GLYPH) // 2
    for y in range(GLYPH):
        for x in range(GLYPH):
            v = HEX.index(m[y * GLYPH + x])
            if v:
                over(px, ((y + o) * SIZE + x + o) * 4, 255, 255, 255, v / 15)
    if text is not None:
        cx, cy, rad = SIZE - 15.5, SIZE - 15.5, 15.0
        for y in range(SIZE):
            for x in range(SIZE):
                d = ((x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2) ** 0.5
                over(px, (y * SIZE + x) * 4, 22, 20, 26, max(0.0, min(1.0, rad + 0.5 - d)))
                over(px, (y * SIZE + x) * 4, 255, 255, 255, max(0.0, min(1.0, rad - 2.5 + 0.5 - d)))
        scale, width = 1.5, 1.35
        left = cx - (len(text) * 6 * scale) / 2
        top = cy - 5 * scale
        for k, ch in enumerate(text):
            lines = STROKES[ch]
            for y in range(SIZE):
                for x in range(SIZE):
                    best = 99.0
                    for line in lines:
                        for (ax, ay), (bx, by) in zip(line, line[1:]):
                            ax, ay = left + (k * 6 + ax) * scale, top + ay * scale
                            bx, by = left + (k * 6 + bx) * scale, top + by * scale
                            dx, dy = bx - ax, by - ay
                            qx, qy = x + 0.5 - ax, y + 0.5 - ay
                            t = max(0.0, min(1.0, (qx * dx + qy * dy) / (dx * dx + dy * dy)))
                            ex, ey = qx - t * dx, qy - t * dy
                            best = min(best, (ex * ex + ey * ey) ** 0.5)
                    over(px, (y * SIZE + x) * 4, 22, 20, 26, max(0.0, min(1.0, width + 0.5 - best)))
    return bytes(px)


def preview(data):
    shots = [("alarm", None), ("cctv", None), ("drill", "2"), ("drill", "-"), ("drill", "16"), ("drill", "8")]
    sheet = Image.new("RGBA", (SIZE * len(shots) + 8 * (len(shots) + 1), SIZE + 16), (122, 25, 25, 255))
    for i, (name, text) in enumerate(shots):
        sheet.alpha_composite(Image.frombytes("RGBA", (SIZE, SIZE), compose(data, name, text)), (8 + i * (SIZE + 8), 8))
    sheet = sheet.resize((sheet.width * 3, sheet.height * 3), Image.NEAREST)
    sheet.save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "preview.png"))


if __name__ == "__main__":
    art = masks()
    write_luau(art)
    print("wrote", os.path.relpath(OUT, ROOT))
    if "--preview" in sys.argv:
        preview(art)
        print("wrote preview.png")
