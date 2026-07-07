#!/usr/bin/env python3
"""Compose store-ready marketing images for ViHi (App Store + Play Store)."""
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = "/Users/codesark/Workspace/neosenth/vihi-codebase"
SRC_DIR = os.path.join(ROOT, "pivot_audit/screenshots")
OUT_BASE = os.path.join(ROOT, "vihi-flutter-app/tools/store_assets")
FONT_DIR = os.path.join(ROOT, "vihi-flutter-app/assets/fonts")
CORMORANT = os.path.join(FONT_DIR, "CormorantGaramond-Variable.ttf")
HANKEN = os.path.join(FONT_DIR, "HankenGrotesk-Variable.ttf")
ICON_SRC = os.path.join(ROOT, "vihi-flutter-app/assets/images/vihi-logo-1024px.png")

BG = (0x0A, 0x08, 0x05)
GLOW = (0x2A, 0x1F, 0x15)
CREAM = (0xF5, 0xEF, 0xE6)
SUB = (0xC9, 0xBF, 0xB2)
BEZEL = (0x1A, 0x15, 0x12)
BEZEL_OUTLINE = (0x3A, 0x32, 0x2A)

SHOTS = [
    ("store_01_home.png", "Beauty, booked at home", "Salon-grade services at your doorstep"),
    ("store_02_storefront.png", "Meet verified pros near you", "Real portfolios, real reviews"),
    ("store_03_slotpicker.png", "Pick your slot in seconds", "Live availability, instant confirmation"),
    ("store_04_takes.png", "Watch pros at work", "Book the look straight from the video"),
    ("store_05_chat.png", "Chat before you book", "Talk details with your pro first"),
    ("store_06_pro_dashboard.png", "Run your beauty business", "Jobs, earnings and bookings in one place"),
]

TARGETS = [("appstore", 1290, 2796), ("play", 1080, 2400)]


def load_font(path, size, weight=None):
    f = ImageFont.truetype(path, size)
    if weight is not None:
        try:
            f.set_variation_by_axes([weight])
        except Exception:
            pass
    return f


def make_background(w, h):
    """#0A0805 with a subtle warm radial glow, center-top."""
    bg = Image.new("RGB", (w, h), BG)
    # Build glow small then upscale for smoothness.
    gw, gh = w // 4, h // 4
    glow = Image.new("L", (gw, gh), 0)
    gd = ImageDraw.Draw(glow)
    cx, cy = gw // 2, int(gh * 0.12)
    rmax = int(gw * 0.85)
    steps = 60
    for i in range(steps, 0, -1):
        r = rmax * i / steps
        # peak alpha subtle (~90/255 pre-blur; multiplied by faint GLOW color anyway)
        a = int(90 * (1 - i / steps) ** 2)
        gd.ellipse([cx - r, cy - r * 1.15, cx + r, cy + r * 1.15], fill=a)
    glow = glow.filter(ImageFilter.GaussianBlur(gw // 12)).resize((w, h), Image.LANCZOS)
    layer = Image.new("RGB", (w, h), GLOW)
    bg = Image.composite(layer, bg, glow)
    return bg


def rounded_mask(size, radius):
    m = Image.new("L", (size[0] * 2, size[1] * 2), 0)
    d = ImageDraw.Draw(m)
    d.rounded_rectangle([0, 0, size[0] * 2 - 1, size[1] * 2 - 1], radius=radius * 2, fill=255)
    return m.resize(size, Image.LANCZOS)


def fit_headline(text, max_width, base_size):
    """Return (font, size) so text fits max_width on one line, shrinking if needed."""
    size = base_size
    while size > 30:
        f = load_font(CORMORANT, size, 600)
        if f.getbbox(text)[2] <= max_width:
            return f, size
        size -= 2
    return load_font(CORMORANT, size, 600), size


def compose_shot(shot_path, headline, subline, W, H):
    canvas = make_background(W, H)
    draw = ImageDraw.Draw(canvas)
    margin = 80
    max_text_w = W - 2 * margin

    # --- Headline (single line; shrink to fit; all fit on one line at these lengths) ---
    hfont, hsize = fit_headline(headline, max_text_w, int(W * 0.085))
    hb = hfont.getbbox(headline)
    hx = (W - (hb[2] - hb[0])) // 2 - hb[0]
    hy = int(H * 0.045)
    draw.text((hx, hy), headline, font=hfont, fill=CREAM)
    h_bottom = hy + (hb[3] - hb[1]) + hb[1]

    # --- Subline ---
    sfont = load_font(HANKEN, int(hsize * 0.40), 450)
    sb = sfont.getbbox(subline)
    sx = (W - (sb[2] - sb[0])) // 2 - sb[0]
    sy = h_bottom + int(hsize * 0.35)
    draw.text((sx, sy), subline, font=sfont, fill=SUB)

    # --- Device-framed screenshot, bottom-anchored, bleeding off bottom ---
    shot = Image.open(shot_path).convert("RGB")
    shot_h = int(H * 0.80)
    shot_w = int(shot.width * shot_h / shot.height)
    shot = shot.resize((shot_w, shot_h), Image.LANCZOS)

    bezel_t = 14
    radius = 55
    frame_w = shot_w + 2 * bezel_t
    frame_h = shot_h + 2 * bezel_t

    # Frame layer (bezel + outline + screenshot + notch), with alpha.
    frame = Image.new("RGBA", (frame_w, frame_h), (0, 0, 0, 0))
    fd = ImageDraw.Draw(frame)
    fd.rounded_rectangle([0, 0, frame_w - 1, frame_h - 1], radius=radius,
                         fill=BEZEL + (255,), outline=BEZEL_OUTLINE + (255,), width=1)
    inner_r = radius - bezel_t
    shot_rgba = shot.convert("RGBA")
    shot_rgba.putalpha(rounded_mask((shot_w, shot_h), inner_r))
    frame.alpha_composite(shot_rgba, (bezel_t, bezel_t))
    # Notch pill, top-center
    nw, nh = 180, 28
    ny = bezel_t + 14
    fd.rounded_rectangle([(frame_w - nw) // 2, ny, (frame_w + nw) // 2, ny + nh],
                         radius=nh // 2, fill=BG + (255,))

    fx = (W - frame_w) // 2
    fy = H - shot_h - bezel_t + 40  # bottom edge bleeds ~40px past canvas

    # Drop shadow
    pad = 120
    shadow = Image.new("RGBA", (frame_w + 2 * pad, frame_h + 2 * pad), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle([pad, pad, pad + frame_w - 1, pad + frame_h - 1],
                         radius=radius, fill=(0, 0, 0, 200))
    shadow = shadow.filter(ImageFilter.GaussianBlur(35))
    canvas.paste(shadow, (fx - pad, fy - pad + 12), shadow)

    canvas.paste(frame, (fx, fy), frame)
    return canvas


def compose_feature_graphic():
    W, H = 1024, 500
    canvas = make_background(W, H)
    draw = ImageDraw.Draw(canvas)
    wf = load_font(CORMORANT, 180, 600)
    wb = wf.getbbox("ViHi")
    wx = int(W * 0.5 - (wb[2] - wb[0]) / 2 - wb[0]) - 30  # slightly left
    wy = int(H * 0.5 - (wb[3] - wb[1]) / 2 - wb[1]) - 30
    draw.text((wx, wy), "ViHi", font=wf, fill=CREAM)
    tf = load_font(HANKEN, 44, 450)
    tag = "Beauty, booked at home"
    tb = tf.getbbox(tag)
    tx = int(wx + (wb[2] - wb[0]) / 2 - (tb[2] - tb[0]) / 2 - tb[0] + wb[0])
    ty = wy + wb[3] + 24
    draw.text((tx, ty), tag, font=tf, fill=SUB)
    return canvas


def main():
    for platform, W, H in TARGETS:
        out_dir = os.path.join(OUT_BASE, platform)
        os.makedirs(out_dir, exist_ok=True)
        for fname, headline, subline in SHOTS:
            img = compose_shot(os.path.join(SRC_DIR, fname), headline, subline, W, H)
            out = os.path.join(out_dir, fname)
            img.save(out, "PNG")
            print(out, img.size)

    play_dir = os.path.join(OUT_BASE, "play")
    fg = compose_feature_graphic()
    fg.save(os.path.join(play_dir, "feature_graphic.png"), "PNG")
    print(os.path.join(play_dir, "feature_graphic.png"), fg.size)

    icon = Image.open(ICON_SRC).convert("RGBA")
    icon = icon.resize((512, 512), Image.LANCZOS)
    # Play icon must be 32-bit PNG; flatten alpha onto white per adaptive bg #FDFDFD
    bg = Image.new("RGBA", (512, 512), (0xFD, 0xFD, 0xFD, 255))
    bg.alpha_composite(icon)
    bg.save(os.path.join(play_dir, "icon_512.png"), "PNG")
    print(os.path.join(play_dir, "icon_512.png"), bg.size)


if __name__ == "__main__":
    main()
