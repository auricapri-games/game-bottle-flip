"""Generate Bottle Flip sprites with retro_8bit (Game Boy) palette.

Each sprite is drawn at 2x the spec'd display size for sharper retina
rendering. PIL is used for transparent PNGs with anti-aliased edges
plus a soft drop shadow composited beneath the sprite.
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "assets" / "sprites"
OUT.mkdir(parents=True, exist_ok=True)

# retro_8bit palette (matches lib/ds/app_colors.dart)
PRIMARY = (155, 188, 15, 255)        # #9BBC0F lime green
SECONDARY = (139, 172, 15, 255)      # #8BAC0F lime darker
BG = (15, 56, 15, 255)               # #0F380F deep
BG_ALT = (48, 98, 48, 255)           # #306230 mid
TEXT = (224, 248, 208, 255)          # #E0F8D0 cream
ACCENT = (48, 98, 48, 255)           # #306230


def _drop_shadow(size, region, blur=4, alpha=110):
    img = Image.new("RGBA", size, (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse(region, fill=(0, 0, 0, alpha))
    return img.filter(ImageFilter.GaussianBlur(blur))


def make_bottle():
    W, H = 100, 280  # 2x of 50x140
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    shadow = _drop_shadow((W, H), [(20, H - 18), (W - 20, H - 4)], blur=5, alpha=120)
    img = Image.alpha_composite(img, shadow)
    d = ImageDraw.Draw(img)
    # Cap (dark)
    d.rounded_rectangle([(36, 4), (64, 38)], radius=4, fill=ACCENT)
    d.rectangle([(38, 36), (62, 46)], fill=BG)
    # Neck taper
    d.polygon([(40, 46), (60, 46), (74, 78), (26, 78)], fill=PRIMARY)
    # Body
    d.rounded_rectangle([(20, 70), (80, 264)], radius=14, fill=PRIMARY)
    # Body inner shading (right side darker)
    d.rounded_rectangle([(58, 78), (76, 256)], radius=8, fill=SECONDARY)
    # Highlight stripe (left)
    d.rounded_rectangle([(26, 84), (38, 248)], radius=4, fill=TEXT)
    # Label band (cream)
    d.rectangle([(20, 130), (80, 198)], fill=TEXT)
    d.rectangle([(20, 130), (80, 138)], fill=ACCENT)
    d.rectangle([(20, 190), (80, 198)], fill=ACCENT)
    # Label glyph "A" (Auri)
    d.polygon([(50, 148), (40, 184), (60, 184)], outline=ACCENT, fill=PRIMARY)
    d.line([(45, 174), (55, 174)], fill=ACCENT, width=2)
    # Outline the bottle
    d.rounded_rectangle([(20, 70), (80, 264)], radius=14, outline=BG, width=2)
    d.rounded_rectangle([(36, 4), (64, 38)], radius=4, outline=BG, width=2)
    img.save(OUT / "bottle.png")
    print(f"wrote bottle.png ({img.size})")


def make_table():
    W, H = 400, 80  # 2x of 200x40
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    shadow = _drop_shadow(
        (W, H), [(30, H - 18), (W - 30, H - 2)], blur=6, alpha=140,
    )
    img = Image.alpha_composite(img, shadow)
    d = ImageDraw.Draw(img)
    # Top surface plank
    d.rounded_rectangle([(0, 6), (W, 38)], radius=6, fill=BG_ALT)
    # Top highlight
    d.rectangle([(4, 8), (W - 4, 14)], fill=PRIMARY)
    # Front face darker
    d.rectangle([(0, 38), (W, 60)], fill=ACCENT)
    # Plank seams
    for x in range(60, W, 60):
        d.line([(x, 8), (x, 36)], fill=BG, width=1)
        d.line([(x, 38), (x, 56)], fill=BG, width=1)
    # Outline whole top
    d.rounded_rectangle([(0, 6), (W, 60)], radius=6, outline=BG, width=2)
    img.save(OUT / "table.png")
    print(f"wrote table.png ({img.size})")


def make_mascot():
    W, H = 320, 440
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    shadow = _drop_shadow(
        (W, H), [(60, H - 30), (W - 60, H - 8)], blur=10, alpha=150,
    )
    img = Image.alpha_composite(img, shadow)
    d = ImageDraw.Draw(img)
    # Cap
    d.rounded_rectangle([(120, 20), (200, 96)], radius=10, fill=ACCENT)
    d.rectangle([(124, 92), (196, 110)], fill=BG)
    # Neck taper
    d.polygon([(126, 110), (194, 110), (224, 154), (96, 154)], fill=PRIMARY)
    # Body
    d.rounded_rectangle([(56, 144), (264, 408)], radius=28, fill=PRIMARY)
    # Right shading
    d.rounded_rectangle([(200, 156), (256, 396)], radius=18, fill=SECONDARY)
    # Highlight stripe
    d.rounded_rectangle([(72, 168), (90, 384)], radius=8, fill=TEXT)
    # Label
    d.rectangle([(56, 226), (264, 320)], fill=TEXT)
    d.rectangle([(56, 226), (264, 234)], fill=ACCENT)
    d.rectangle([(56, 312), (264, 320)], fill=ACCENT)
    # Label text "AURI"
    d.text((118, 258), "AURI", fill=ACCENT)
    # Eyes on cap
    d.ellipse([(134, 44), (158, 70)], fill=TEXT)
    d.ellipse([(162, 44), (186, 70)], fill=TEXT)
    d.ellipse([(140, 50), (152, 64)], fill=BG)
    d.ellipse([(168, 50), (180, 64)], fill=BG)
    d.ellipse([(144, 54), (148, 58)], fill=TEXT)
    d.ellipse([(172, 54), (176, 58)], fill=TEXT)
    # Smile
    d.arc([(146, 70), (174, 86)], start=0, end=180, fill=BG, width=3)
    # Outlines
    d.rounded_rectangle([(56, 144), (264, 408)], radius=28, outline=BG, width=3)
    d.rounded_rectangle([(120, 20), (200, 96)], radius=10, outline=BG, width=3)
    img.save(OUT / "mascot.png")
    print(f"wrote mascot.png ({img.size})")


def make_target():
    W, H = 240, 60
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.rounded_rectangle([(8, 14), (W - 8, H - 8)], radius=18, fill=(155, 188, 15, 110))
    glow = glow.filter(ImageFilter.GaussianBlur(8))
    img = Image.alpha_composite(img, glow)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([(20, 18), (W - 20, H - 12)], radius=12, fill=PRIMARY)
    d.rounded_rectangle([(28, 22), (W - 28, H - 16)], radius=8, fill=TEXT)
    d.rounded_rectangle([(20, 18), (W - 20, H - 12)], radius=12, outline=BG, width=2)
    img.save(OUT / "target.png")
    print(f"wrote target.png ({img.size})")


def make_spark():
    W, H = 64, 64
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx, cy = W // 2, H // 2
    points = []
    for i in range(10):
        ang = (i / 10) * math.pi * 2
        r = 28 if i % 2 == 0 else 12
        points.append((cx + math.cos(ang) * r, cy + math.sin(ang) * r))
    d.polygon(points, fill=TEXT, outline=PRIMARY)
    img.save(OUT / "spark.png")
    print(f"wrote spark.png ({img.size})")


if __name__ == "__main__":
    make_bottle()
    make_table()
    make_mascot()
    make_target()
    make_spark()
    print("\nDone. Output dir:", OUT)
