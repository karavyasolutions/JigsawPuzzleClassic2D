"""Draws every brand image of "Jigsaw Puzzle Classic 2D" from code.

Run from the project root:  python3 -I tool/make_brand_assets.py

Writes
  store_assets/   Play Store icon (512), feature graphic (1024x500), splash, logo
  android/app/src/main/res/   launcher icons (legacy, round, adaptive) and splash logo

Original artwork: four jigsaw pieces in the game's own colours.
"""
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "android/app/src/main/res")
OUT = os.path.join(ROOT, "store_assets")
FONT_TITLE = os.path.join(ROOT, "assets/fonts/LilitaOne-Regular.ttf")
FONT_BODY = os.path.join(ROOT, "assets/fonts/Fredoka.ttf")

NAVY = (15, 12, 46)
INDIGO = (38, 28, 105)
PURPLE = (106, 69, 214)
CYAN = (51, 221, 240)
YELLOW = (255, 200, 58)
RED = (242, 71, 91)
BLUE = (46, 139, 255)
GREEN = (46, 196, 110)
WHITE = (255, 255, 255)


def lerp(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(len(a)))


def gradient(w, h, top, bottom, radial_glow=None):
    """Vertical gradient, optional soft glow colour in the middle."""
    img = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        d.line([(0, y), (w, y)], fill=lerp(top, bottom, y / max(1, h - 1)))
    if radial_glow:
        glow = Image.new("L", (w, h), 0)
        gd = ImageDraw.Draw(glow)
        r = int(min(w, h) * 0.42)
        cx, cy = radial_glow[1]
        gd.ellipse([cx - r, cy - r, cx + r, cy + r], fill=150)
        glow = glow.filter(ImageFilter.GaussianBlur(r * 0.5))
        img = Image.composite(Image.new("RGB", (w, h), radial_glow[0]), img, glow)
    return img


def pieces(size, outline=True, shadow=True):
    """2x2 block of interlocking jigsaw pieces on a transparent square."""
    ss = 4
    S = size * ss
    cell = S * 0.36
    ox = (S - 2 * cell) / 2
    oy = (S - 2 * cell) / 2
    knob = cell * 0.17
    colors = [RED, BLUE, YELLOW, GREEN]  # TL, TR, BL, BR
    sq = [(ox, oy), (ox + cell, oy), (ox, oy + cell), (ox + cell, oy + cell)]
    # (owner piece, knob centre): the owner's tab pokes into its neighbour.
    knobs = [
        (0, (ox + cell + knob * 0.75, oy + cell / 2)),  # TL -> TR
        (1, (ox + cell * 1.5, oy + cell + knob * 0.75)),  # TR -> BR
        (3, (ox + cell - knob * 0.75, oy + cell * 1.5)),  # BR -> BL
        (2, (ox + cell / 2, oy + cell - knob * 0.75)),  # BL -> TL
    ]
    layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    union = Image.new("L", (S, S), 0)
    masks = []
    for i in range(4):
        m = Image.new("L", (S, S), 0)
        md = ImageDraw.Draw(m)
        x, y = sq[i]
        md.rectangle([x, y, x + cell - 1, y + cell - 1], fill=255)
        for owner, (cx, cy) in knobs:
            box = [cx - knob, cy - knob, cx + knob, cy + knob]
            md.ellipse(box, fill=255 if owner == i else 0)
        masks.append(m)
        union.paste(255, (0, 0), m)
    if shadow:
        sh = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        sm = union.filter(ImageFilter.GaussianBlur(S * 0.02)).point(lambda v: int(v * 0.55))
        sh.paste((5, 3, 25, 255), (0, int(S * 0.025)), sm)
        layer = Image.alpha_composite(layer, sh)
    border = int(S * 0.012)
    for i in range(4):
        m = masks[i]
        x, y = sq[i]
        fill = Image.new("RGBA", (S, S))
        fd = ImageDraw.Draw(fill)
        top = lerp(colors[i], WHITE, 0.22)
        bot = lerp(colors[i], (0, 0, 0), 0.18)
        y0, y1 = int(y - knob * 2), int(y + cell + knob * 2)
        for yy in range(max(0, y0), min(S, y1)):
            fd.line([(0, yy), (S, yy)], fill=top + (255,) if yy < y0 else lerp(top, bot, (yy - y0) / (y1 - y0)) + (255,))
        piece = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        piece.paste(fill, (0, 0), m)
        # Glossy highlight on the upper part of each piece.
        hl = Image.new("L", (S, S), 0)
        rrect(ImageDraw.Draw(hl), [x + cell * 0.12, y + cell * 0.1, x + cell * 0.88, y + cell * 0.42], cell * 0.15, 70)
        hl = Image.composite(hl, Image.new("L", (S, S), 0), m).filter(ImageFilter.GaussianBlur(S * 0.006))
        piece.paste((255, 255, 255, 255), (0, 0), Image.composite(hl, Image.new("L", (S, S), 0), m))
        piece.putalpha(Image.composite(m, Image.new("L", (S, S), 0), m))
        if outline:
            # Fast erosion: blur, then keep only pixels well inside the shape.
            inner = m.filter(ImageFilter.BoxBlur(border)).point(lambda v: 255 if v > 250 else 0)
            edge = Image.composite(m, Image.new("L", (S, S), 0), inner.point(lambda v: 255 - v))
            piece.paste((255, 255, 255, 240), (0, 0), edge)
        layer = Image.alpha_composite(layer, piece)
    return layer.resize((size, size), Image.LANCZOS)


def rounded_mask(size, radius_frac):
    ss = 4
    m = Image.new("L", (size * ss, size * ss), 0)
    r = int(size * ss * radius_frac)
    d = ImageDraw.Draw(m)
    d.rectangle([r, 0, size * ss - r, size * ss], fill=255)
    d.rectangle([0, r, size * ss, size * ss - r], fill=255)
    for cx, cy in [(r, r), (size * ss - r, r), (r, size * ss - r), (size * ss - r, size * ss - r)]:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=255)
    return m.resize((size, size), Image.LANCZOS)


def circle_mask(size):
    ss = 4
    m = Image.new("L", (size * ss, size * ss), 0)
    ImageDraw.Draw(m).ellipse([0, 0, size * ss - 1, size * ss - 1], fill=255)
    return m.resize((size, size), Image.LANCZOS)


def icon_square(size, piece_scale=1.0):
    """Full-bleed square icon: brand gradient + pieces (Play Store / legacy)."""
    bg = gradient(size, size, INDIGO, NAVY, radial_glow=(PURPLE, (size // 2, int(size * 0.45))))
    p = pieces(int(size * piece_scale))
    off = (size - p.width) // 2
    img = bg.convert("RGBA")
    img.alpha_composite(p, (off, off + int(size * 0.01)))
    return img


def rrect(d, box, r, fill, outline=None, width=0):
    """Rounded rectangle (Pillow 7 has no rounded_rectangle)."""
    x0, y0, x1, y1 = [int(v) for v in box]
    r = int(min(r, (x1 - x0) / 2, (y1 - y0) / 2))
    if outline:
        rrect(d, box, r, outline)
        x0, y0, x1, y1 = x0 + width, y0 + width, x1 - width, y1 - width
        r = max(0, r - width)
    d.rectangle([x0 + r, y0, x1 - r, y1], fill=fill)
    d.rectangle([x0, y0 + r, x1, y1 - r], fill=fill)
    for cx, cy in [(x0 + r, y0 + r), (x1 - r, y0 + r), (x0 + r, y1 - r), (x1 - r, y1 - r)]:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=fill)


def text(draw, xy, s, font, fill, stroke=0, stroke_fill=NAVY, anchor="la"):
    """anchor 'ma' = xy is the top centre, 'la' = top left (Pillow 7 has no anchor)."""
    x, y = xy
    if anchor == "ma":
        x -= draw.textsize(s, font=font, stroke_width=stroke)[0] / 2
    draw.text((x, y), s, font=font, fill=fill, stroke_width=stroke, stroke_fill=stroke_fill)


def title_block(img, cx, top, scale, align="center"):
    """JIGSAW / PUZZLE / CLASSIC 2D title, game style (outlined bubble text)."""
    d = ImageDraw.Draw(img)
    f1 = ImageFont.truetype(FONT_TITLE, int(118 * scale))
    f2 = ImageFont.truetype(FONT_TITLE, int(100 * scale))
    f3 = ImageFont.truetype(FONT_TITLE, int(50 * scale))
    anchor = "ma" if align == "center" else "la"
    y = top
    for word, font, col in [("JIGSAW", f1, CYAN), ("PUZZLE", f2, YELLOW)]:
        # Drop shadow, then outlined text.
        text(d, (cx, y + int(8 * scale)), word, font, (5, 3, 25), int(9 * scale), (5, 3, 25), anchor)
        text(d, (cx, y), word, font, col, int(9 * scale), NAVY, anchor)
        y += int(font.size * 1.02)
    # CLASSIC 2D ribbon.
    w = d.textsize("CLASSIC 2D", font=f3)[0]
    pad = int(26 * scale)
    h = int(f3.size * 1.35)
    x0 = cx - w / 2 - pad if align == "center" else cx
    box = [x0, y + int(6 * scale), x0 + w + 2 * pad, y + int(6 * scale) + h]
    rrect(d, box, h // 2, RED, WHITE, max(2, int(4 * scale)))
    text(d, ((box[0] + box[2]) / 2, box[1] + h * 0.14), "CLASSIC 2D", f3, WHITE, int(3 * scale), (150, 25, 45), "ma")
    return box[3]


def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, optimize=True)
    print("wrote", os.path.relpath(path, ROOT), img.size)


def confetti(img, seed, count, alpha=60):
    """Faint scattered mini pieces in the background."""
    import random

    rnd = random.Random(seed)
    for _ in range(count):
        s = rnd.randint(int(img.height * 0.08), int(img.height * 0.16))
        p = pieces(s, outline=False, shadow=False).rotate(rnd.randint(0, 359), expand=True, resample=Image.BICUBIC)
        a = p.split()[3].point(lambda v: v * alpha // 255)
        p.putalpha(a)
        img.paste(p, (rnd.randint(-s // 2, img.width - s // 2), rnd.randint(-s // 2, img.height - s // 2)), p)


def main():
    # ---- Store icon 512 (full-bleed square; Play applies the rounded mask).
    save(icon_square(512).convert("RGB"), os.path.join(OUT, "app_icon_512.png"))

    # ---- Transparent logo (for any use: website, promo, store listing).
    logo = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    logo.alpha_composite(pieces(1024))
    save(logo, os.path.join(OUT, "logo_transparent_1024.png"))

    # ---- Feature graphic 1024 x 500.
    fg = gradient(1024, 500, INDIGO, NAVY, radial_glow=(PURPLE, (270, 250))).convert("RGBA")
    confetti(fg, 7, 9, 45)
    p = pieces(430)
    fg.alpha_composite(p, (55, 40))
    title_block(fg, 720, 70, 1.0)
    d = ImageDraw.Draw(fg)
    fb = ImageFont.truetype(FONT_BODY, 30)
    text(d, (720, 420), "Swap • Solve • Complete the Picture", fb, (220, 214, 255), 0, NAVY, "ma")
    save(fg.convert("RGB"), os.path.join(OUT, "feature_graphic_1024x500.png"))

    # ---- Splash screen (portrait phone, 1080 x 1920).
    sp = gradient(1080, 1920, INDIGO, NAVY, radial_glow=(PURPLE, (540, 760))).convert("RGBA")
    confetti(sp, 3, 14, 40)
    sp.alpha_composite(pieces(700), (190, 420))
    bottom = title_block(sp, 540, 1130, 1.45)
    d = ImageDraw.Draw(sp)
    fb = ImageFont.truetype(FONT_BODY, 46)
    text(d, (540, bottom + 60), "Swap • Solve • Complete", fb, (200, 192, 245), 0, NAVY, "ma")
    save(sp.convert("RGB"), os.path.join(OUT, "splash_screen_1080x1920.png"))

    # ---- Android launcher icons.
    legacy = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    for dpi, px in legacy.items():
        big = icon_square(px * 4)
        sq = Image.new("RGBA", big.size, (0, 0, 0, 0))
        sq.paste(big, (0, 0), rounded_mask(big.width, 0.2))
        save(sq.resize((px, px), Image.LANCZOS), os.path.join(RES, f"mipmap-{dpi}", "ic_launcher.png"))
        rd = Image.new("RGBA", big.size, (0, 0, 0, 0))
        rd.paste(big, (0, 0), circle_mask(big.width))
        save(rd.resize((px, px), Image.LANCZOS), os.path.join(RES, f"mipmap-{dpi}", "ic_launcher_round.png"))
        # Adaptive icon layers (108dp canvas; art inside the 66dp safe zone).
        a = int(px * 108 / 48)
        fgl = Image.new("RGBA", (a, a), (0, 0, 0, 0))
        pc = pieces(int(a * 0.70))
        fgl.alpha_composite(pc, ((a - pc.width) // 2, (a - pc.height) // 2))
        save(fgl, os.path.join(RES, f"mipmap-{dpi}", "ic_launcher_foreground.png"))
        bgl = gradient(a, a, INDIGO, NAVY, radial_glow=(PURPLE, (a // 2, int(a * 0.45))))
        save(bgl, os.path.join(RES, f"mipmap-{dpi}", "ic_launcher_background.png"))

    # ---- Native splash logo (shown before Flutter starts).
    sl = Image.new("RGBA", (576, 576), (0, 0, 0, 0))
    pc = pieces(440)
    sl.alpha_composite(pc, ((576 - 440) // 2, (576 - 440) // 2))
    save(sl, os.path.join(RES, "drawable-nodpi", "splash_logo.png"))
    # Android 12+ splash icon: 288dp canvas, the system crops it to a 192dp
    # circle, so the pieces stay inside that circle.
    si = Image.new("RGBA", (576, 576), (0, 0, 0, 0))
    pc = pieces(360)
    si.alpha_composite(pc, ((576 - 360) // 2, (576 - 360) // 2))
    save(si, os.path.join(RES, "drawable-nodpi", "splash_icon.png"))


if __name__ == "__main__":
    main()
