#!/usr/bin/env python3
"""Post-capture retouch for store marketing screenshots.

Runs between the Flutter capture test and compose.py:
  - store_02: paste a real avatar photo into the monogram circle
    (mask excludes the verified badge so it stays on top).
  - store_04: composite a real portrait still behind the takes player
    chrome (the test player renders an empty black viewport).
Idempotent: always re-reads the raw captures written by the test.
"""
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance
import os

CAP = os.path.join(os.path.dirname(__file__), '../../../pivot_audit/screenshots')
SEED = ('/private/tmp/claude-501/-Users-codesark-Workspace-neosenth-vihi-codebase/'
        '78eef8b7-b9f3-4834-bb98-828820750431/scratchpad/seed_images')

def cover(im, w, h):
    s = max(w / im.width, h / im.height)
    im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
    x, y = (im.width - w) // 2, (im.height - h) // 2
    return im.crop((x, y, x + w, y + h))

# ── store_02: real avatar photo into the monogram ring ──────────────────────
shot = Image.open(f'{CAP}/store_02_storefront.png').convert('RGB')
avatar = cover(Image.open(f'{SEED}/avatar_01.jpg').convert('RGB'), 236, 236)
cx, cy, r = 197, 185, 118        # ring interior
bx, by, br = 286, 273, 44        # verified badge (keep on top)
mask = Image.new('L', shot.size, 0)
d = ImageDraw.Draw(mask)
d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=255)
d.ellipse((bx - br, by - br, bx + br, by + br), fill=0)
mask = mask.filter(ImageFilter.GaussianBlur(1))
layer = Image.new('RGB', shot.size)
layer.paste(avatar, (cx - r, cy - r))
shot.paste(layer, (0, 0), mask)
shot.save(f'{CAP}/store_02_storefront.png')
print('store_02 avatar pasted')

# ── store_04: portrait still behind the player chrome ───────────────────────
shot = Image.open(f'{CAP}/store_04_takes.png').convert('RGB')
still = cover(Image.open(f'{SEED}/take_bridal.jpg').convert('RGB'), *shot.size)
still = ImageEnhance.Brightness(still).enhance(0.60)
# Alpha: keep chrome (non-black pixels); reveal still where viewport is black.
gray = shot.convert('L')
# luminance <= 10 → fully transparent; 10..26 → feathered
alpha = gray.point(lambda v: 0 if v <= 10 else (min(255, (v - 10) * 16)))
alpha = alpha.filter(ImageFilter.GaussianBlur(0.8))
out = still.copy()
out.paste(shot, (0, 0), alpha)
out.save(f'{CAP}/store_04_takes.png')
print('store_04 still composited')
