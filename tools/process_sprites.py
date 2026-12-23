#!/usr/bin/env python3
"""
Process generated character sprites (magenta chroma-key -> crisp transparent PNG),
render the rolling_pin sprite, compose menu_hero and app_icon using the real game
characters, populate Android mipmaps & Web icons, and emit a contact sheet for QA.
"""

import glob
import math
import os
from collections import deque
from PIL import Image, ImageDraw, ImageFilter, ImageChops

ARTIFACT_DIR = (
    "/home/antigravity/.gemini/jetski/brain/v1/default/"
    "jetski_remote_agents_3p_devbox/a5a5eb6c-85c9-49e1-bf72-9c9a1c3c44ae"
)
PROJECT_DIR = "/home/antigravity/firin_muhafizlari"
OUT_IMAGES = os.path.join(PROJECT_DIR, "assets", "images")
SCRATCH_DIR = os.path.join(ARTIFACT_DIR, "scratch")
os.makedirs(OUT_IMAGES, exist_ok=True)
os.makedirs(SCRATCH_DIR, exist_ok=True)

SPRITES = [
    "yeast_lantern",
    "cookie_archer",
    "waffle_shield",
    "mint_macaron",
    "double_pretzel",
    "cinnamon_bomb",
    "burnt_toast",
    "pan_helm_loaf",
    "oven_wisp",
    "dough_slime",
    "mini_crumb",
    "charcoal_golem",
    "yeast_orb",
]


def find_source(name: str) -> str:
    pattern = os.path.join(ARTIFACT_DIR, f"sprite_{name}_*.jpg")
    matches = sorted(glob.glob(pattern))
    if not matches:
        pattern_png = os.path.join(ARTIFACT_DIR, f"sprite_{name}_*.png")
        matches = sorted(glob.glob(pattern_png))
    if not matches:
        raise FileNotFoundError(f"Could not find generated sprite for {name}")
    return matches[-1]


def magenta_score(r: int, g: int, b: int) -> float:
    """
    Returns how strongly a pixel resembles the #FF00FF chroma key background.
    High when both R and B strongly exceed G and R ~= B.
    """
    min_rb = min(r, b)
    rb_diff = abs(r - b)
    excess = min_rb - g
    if excess <= 0:
        return 0.0
    # Penalize strong R/B imbalance (protects warm orange/amber glow & blue ice)
    score = excess - 0.55 * rb_diff
    return max(0.0, score)


def remove_magenta_background(img: Image.Image, target_size: int = 256) -> Image.Image:
    rgba = img.convert("RGBA")
    w, h = rgba.size
    px = rgba.load()

    # Pass 1: Compute per-pixel alpha & spill suppression for pure & fringe magenta
    # Because none of our bakery/soot/mint characters contain bright magenta,
    # both outer backdrop and interior holes (pretzel loops, whisk wires, lantern bars)
    # key cleanly!
    is_bg = [[False] * w for _ in range(h)]
    scores = [[0.0] * w for _ in range(h)]

    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            s = magenta_score(r, g, b)
            scores[y][x] = s
            if s >= 95.0:
                is_bg[y][x] = True

    # Smooth transition + de-spill along fringes touching background
    # Also run a dilation of 2px from is_bg to identify halo pixels
    near_bg = [[False] * w for _ in range(h)]
    q = deque()
    for y in range(h):
        for x in range(w):
            if is_bg[y][x]:
                near_bg[y][x] = True
                q.append((x, y, 0))

    while q:
        x, y, d = q.popleft()
        if d >= 3:
            continue
        for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < w and 0 <= ny < h and not near_bg[ny][nx]:
                near_bg[ny][nx] = True
                q.append((nx, ny, d + 1))

    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            s = scores[y][x]
            if s >= 105.0:
                px[x, y] = (0, 0, 0, 0)
            elif s > 22.0 and near_bg[y][x]:
                # Smooth alpha feathering in fringe zone [22..105]
                t = (s - 22.0) / (105.0 - 22.0)
                new_a = int(round(255 * (1.0 - t)))
                # Spill suppression: replace magenta tint by clamping R and B toward G
                # while preserving warm highlights
                if new_a <= 8:
                    px[x, y] = (0, 0, 0, 0)
                else:
                    # Un-premultiply roughly against (255, 0, 255)
                    alpha_f = new_a / 255.0
                    nr = max(0, min(255, int((r - 255 * (1.0 - alpha_f)) / alpha_f)))
                    ng = max(0, min(255, int(g / alpha_f)))
                    nb = max(0, min(255, int((b - 255 * (1.0 - alpha_f)) / alpha_f)))
                    # Extra magenta clamp so pink fringe never survives
                    if nb > ng and nr > ng:
                        spill = min(nr - ng, nb - ng)
                        nr = max(0, int(nr - spill * 0.75))
                        nb = max(0, int(nb - spill * 0.85))
                    px[x, y] = (nr, ng, nb, new_a)
            elif s > 35.0:
                # Deep interior tiny magenta specks (e.g., inside lantern scrollwork)
                t = min(1.0, (s - 35.0) / 60.0)
                new_a = int(round(255 * (1.0 - t)))
                if new_a <= 12:
                    px[x, y] = (0, 0, 0, 0)
                else:
                    spill = min(r - g, b - g)
                    nr = max(0, int(r - spill * 0.7))
                    nb = max(0, int(b - spill * 0.8))
                    px[x, y] = (nr, g, nb, new_a)

    # Remove tiny isolated stray dust islands outside the main character
    alpha_band = rgba.split()[3]
    bbox = alpha_band.getbbox()
    if bbox:
        cropped = rgba.crop(bbox)
    else:
        cropped = rgba

    # Fit nicely inside square canvas with 8% margin
    cw, ch = cropped.size
    inner = int(target_size * 0.88)
    scale = min(inner / cw, inner / ch)
    nw = max(1, int(round(cw * scale)))
    nh = max(1, int(round(ch * scale)))
    resized = cropped.resize((nw, nh), Image.Resampling.LANCZOS)

    canvas = Image.new("RGBA", (target_size, target_size), (0, 0, 0, 0))
    ox = (target_size - nw) // 2
    oy = (target_size - nh) // 2
    canvas.paste(resized, (ox, oy), resized)
    return canvas


def create_rolling_pin_sprite(size: int = 256) -> Image.Image:
    """Hand-shaded horizontal wooden bakery rolling pin with brass ferrules & flour dusting."""
    scale = 4
    s = size * scale
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    ink = (56, 30, 18, 255)
    outline_w = 18

    cy = s // 2
    # Main barrel bounds
    bx0, bx1 = int(s * 0.22), int(s * 0.78)
    by0, by1 = int(cy - s * 0.145), int(cy + s * 0.145)

    # Left & Right Handles
    hy0, hy1 = int(cy - s * 0.068), int(cy + s * 0.068)
    for hx0, hx1, is_left in [
        (int(s * 0.045), int(s * 0.23), True),
        (int(s * 0.77), int(s * 0.955), False),
    ]:
        # Handle wood shape
        draw.rounded_rectangle(
            [hx0, hy0, hx1, hy1],
            radius=int(s * 0.06),
            fill=(166, 98, 48, 255),
            outline=ink,
            width=outline_w,
        )
        # Handle highlight stripe
        draw.rounded_rectangle(
            [hx0 + 24, hy0 + 18, hx1 - 24, int(cy - s * 0.01)],
            radius=int(s * 0.025),
            fill=(214, 152, 92, 255),
        )
        # Handle bottom shadow
        draw.rounded_rectangle(
            [hx0 + 24, int(cy + s * 0.015), hx1 - 24, hy1 - 16],
            radius=int(s * 0.02),
            fill=(122, 66, 30, 255),
        )
        # Brass ferrule ring next to barrel
        fx0 = bx0 - int(s * 0.045) if is_left else bx1 - int(s * 0.01)
        fx1 = bx0 + int(s * 0.01) if is_left else bx1 + int(s * 0.045)
        draw.rounded_rectangle(
            [fx0, int(cy - s * 0.085), fx1, int(cy + s * 0.085)],
            radius=16,
            fill=(235, 182, 66, 255),
            outline=ink,
            width=14,
        )
        draw.rectangle(
            [fx0 + 14, int(cy - s * 0.055), fx1 - 14, int(cy - s * 0.015)],
            fill=(255, 232, 150, 255),
        )

    # Barrel base with horizontal wood gradient via layered bands
    barrel_mask = Image.new("L", (s, s), 0)
    md = ImageDraw.Draw(barrel_mask)
    md.rounded_rectangle([bx0, by0, bx1, by1], radius=int(s * 0.055), fill=255)

    grad = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grad)
    barrel_h = by1 - by0
    for y in range(by0, by1 + 1):
        t = (y - by0) / max(1, barrel_h)
        # Cylinder lighting curve: bright cream-oak top highlight, warm honey mid, rich caramel shadow
        if t < 0.25:
            k = t / 0.25
            r = int(236 * (1 - k) + 252 * k)
            g = int(192 * (1 - k) + 224 * k)
            b = int(134 * (1 - k) + 168 * k)
        elif t < 0.65:
            k = (t - 0.25) / 0.40
            r = int(252 * (1 - k) + 206 * k)
            g = int(224 * (1 - k) + 142 * k)
            b = int(168 * (1 - k) + 78 * k)
        else:
            k = (t - 0.65) / 0.35
            r = int(206 * (1 - k) + 142 * k)
            g = int(142 * (1 - k) + 84 * k)
            b = int(78 * (1 - k) + 42 * k)
        gd.line([(bx0, y), (bx1, y)], fill=(r, g, b, 255))

    # Subtle woodgrain streaks on barrel
    for offset, col in [
        (-0.075, (186, 126, 72, 110)),
        (-0.02, (164, 102, 52, 90)),
        (0.04, (148, 88, 42, 110)),
        (0.085, (118, 66, 30, 120)),
    ]:
        yy = int(cy + s * offset)
        gd.line([(bx0 + 30, yy), (bx1 - 30, yy + 8)], fill=col, width=8)

    # Soft white flour dusting patch on upper-center barrel
    flour = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    fd = ImageDraw.Draw(flour)
    for fx, fy, rx, ry, a in [
        (0.45, 0.44, 0.08, 0.035, 165),
        (0.56, 0.47, 0.06, 0.03, 145),
        (0.36, 0.49, 0.045, 0.025, 120),
        (0.62, 0.44, 0.035, 0.02, 130),
    ]:
        fd.ellipse(
            [
                int(s * (fx - rx)),
                int(s * (fy - ry)),
                int(s * (fx + rx)),
                int(s * (fy + ry)),
            ],
            fill=(255, 250, 240, a),
        )
    flour = flour.filter(ImageFilter.GaussianBlur(radius=14))
    grad = Image.alpha_composite(grad, flour)

    img.paste(grad, (0, 0), barrel_mask)

    # Barrel espresso ink outline
    draw.rounded_rectangle(
        [bx0, by0, bx1, by1],
        radius=int(s * 0.055),
        outline=ink,
        width=outline_w,
    )
    # Specular crisp white highlight dash
    draw.rounded_rectangle(
        [bx0 + 48, by0 + 34, bx1 - 90, by0 + 56],
        radius=11,
        fill=(255, 248, 232, 175),
    )

    return img.resize((size, size), Image.Resampling.LANCZOS)


def create_menu_hero(sprites: dict[str, Image.Image]) -> Image.Image:
    """Compose a rich, cozy storybook bakery hero banner featuring the actual game characters."""
    w, h = 960, 600
    img = Image.new("RGBA", (w, h), (44, 24, 16, 255))
    draw = ImageDraw.Draw(img)

    # Warm sunlit bakery wall gradient (top caramel-terracotta to honey glow)
    for y in range(h):
        t = y / h
        r = int(88 * (1 - t) + 216 * t)
        g = int(42 * (1 - t) + 132 * t)
        b = int(28 * (1 - t) + 64 * t)
        draw.line([(0, y), (w, y)], fill=(r, g, b, 255))

    # Brick oven arch in upper center background
    oven_cx, oven_cy = w // 2, 235
    # Subtle brick wall pattern on upper backdrop
    for row in range(8):
        by = row * 44
        offset = 44 if row % 2 == 1 else 0
        draw.line([(0, by), (w, by)], fill=(66, 28, 18, 95), width=3)
        for bx in range(offset, w, 88):
            draw.line([(bx, by), (bx, by + 44)], fill=(66, 28, 18, 95), width=3)

    # Outer brick arch frame
    draw.pieslice(
        [oven_cx - 310, oven_cy - 210, oven_cx + 310, oven_cy + 230],
        180,
        360,
        fill=(146, 68, 40, 255),
        outline=(54, 24, 14, 255),
        width=10,
    )
    draw.rectangle(
        [oven_cx - 310, oven_cy, oven_cx + 310, 390],
        fill=(146, 68, 40, 255),
        outline=(54, 24, 14, 255),
        width=10,
    )
    # Arch radial brick joints
    for deg in range(195, 355, 16):
        rad = math.radians(deg)
        x0 = int(oven_cx + math.cos(rad) * 238)
        y0 = int(oven_cy + math.sin(rad) * 165)
        x1 = int(oven_cx + math.cos(rad) * 308)
        y1 = int(oven_cy + math.sin(rad) * 210)
        draw.line([(x0, y0), (x1, y1)], fill=(68, 28, 16, 175), width=5)

    # Inner glowing brick oven opening
    draw.pieslice(
        [oven_cx - 240, oven_cy - 150, oven_cx + 240, oven_cy + 185],
        180,
        360,
        fill=(46, 18, 12, 255),
        outline=(54, 24, 14, 255),
        width=8,
    )
    draw.rectangle(
        [oven_cx - 240, oven_cy, oven_cx + 240, 375],
        fill=(46, 18, 12, 255),
    )

    # Warm fire glow inside the oven
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([oven_cx - 220, 140, oven_cx + 220, 410], fill=(255, 140, 42, 175))
    gd.ellipse([oven_cx - 135, 195, oven_cx + 135, 375], fill=(255, 212, 98, 195))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=42))
    img = Image.alpha_composite(img, glow)
    draw = ImageDraw.Draw(img)

    # Warm oak pastry countertop in the foreground (bottom half)
    counter_y = 355
    draw.rectangle([0, counter_y, w, h], fill=(196, 132, 74, 255))
    # Checkerboard perspective bakery tiles on the counter
    for row in range(4):
        y0 = counter_y + row * 62
        y1 = min(h, y0 + 62)
        for col in range(8):
            x0 = col * (w // 8)
            x1 = x0 + (w // 8)
            is_light = (row + col) % 2 == 0
            c = (244, 224, 194, 255) if is_light else (218, 174, 122, 255)
            draw.rectangle([x0, y0, x1, y1], fill=c)
    # Counter top lip bevel
    draw.rectangle([0, counter_y - 10, w, counter_y + 8], fill=(116, 62, 30, 255))
    draw.rectangle([0, counter_y - 10, w, counter_y - 4], fill=(240, 196, 136, 255))

    # Helper to paste character with soft warm contact shadow
    def place_char(name: str, cx: int, bottom_y: int, sz: int, flip: bool = False):
        sp = sprites[name].resize((sz, sz), Image.Resampling.LANCZOS)
        if flip:
            sp = sp.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        sh = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        sd = ImageDraw.Draw(sh)
        sd.ellipse(
            [cx - int(sz * 0.34), bottom_y - int(sz * 0.14), cx + int(sz * 0.34), bottom_y + int(sz * 0.04)],
            fill=(45, 22, 12, 110),
        )
        sh = sh.filter(ImageFilter.GaussianBlur(radius=8))
        nonlocal img
        img = Image.alpha_composite(img, sh)
        img.alpha_composite(sp, (cx - sz // 2, bottom_y - sz))

    # Enemies emerging playfully from inside the fiery oven arch (background)
    place_char("charcoal_golem", oven_cx, 362, 210)
    place_char("burnt_toast", oven_cx - 135, 362, 138)
    place_char("pan_helm_loaf", oven_cx + 135, 362, 140)
    place_char("oven_wisp", oven_cx + 195, 290, 118)

    # Glowing Golden Yeast orbs floating in warm sunlight
    for ox, oy, osz in [(125, 165, 76), (835, 160, 78), (275, 110, 56)]:
        orb = sprites["yeast_orb"].resize((osz, osz), Image.Resampling.LANCZOS)
        img.alpha_composite(orb, (ox - osz // 2, oy - osz // 2))

    # Hero Defenders standing proudly in the foreground!
    place_char("yeast_lantern", 120, 528, 190)
    place_char("mint_macaron", 835, 530, 198)
    place_char("double_pretzel", 665, 550, 210)
    place_char("cookie_archer", 300, 555, 220)
    place_char("waffle_shield", 485, 576, 232)

    # Subtle warm vignette border for depth
    vignette = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    vd = ImageDraw.Draw(vignette)
    for i in range(28):
        alpha = int((28 - i) * 3.0)
        vd.rectangle([i * 2, i * 2, w - 1 - i * 2, h - 1 - i * 2], outline=(38, 16, 8, alpha), width=2)
    img = Image.alpha_composite(img, vignette)
    return img


def create_app_icon(sprites: dict[str, Image.Image], size: int = 512) -> Image.Image:
    """Create a bold, crisp, unmistakable mobile app icon."""
    img = Image.new("RGBA", (size, size), (242, 162, 54, 255))
    draw = ImageDraw.Draw(img)

    # Warm honey-cinnamon radial sunburst
    cx, cy = size // 2, size // 2
    for r in range(int(size * 0.78), 0, -4):
        t = r / (size * 0.78)
        cr = int(255 * (1 - t) + 196 * t)
        cg = int(226 * (1 - t) + 92 * t)
        cb = int(134 * (1 - t) + 32 * t)
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(cr, cg, cb, 255))

    # Sunburst rays
    rays = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rays)
    for i in range(12):
        a0 = i * 30
        rd.pieslice([-120, -120, size + 120, size + 120], a0, a0 + 14, fill=(255, 245, 200, 48))
    img = Image.alpha_composite(img, rays)

    # Warm espresso crest ring
    draw = ImageDraw.Draw(img)
    pad = 22
    draw.rounded_rectangle(
        [pad, pad, size - pad, size - pad],
        radius=96,
        outline=(74, 34, 18, 255),
        width=18,
    )
    draw.rounded_rectangle(
        [pad + 12, pad + 12, size - pad - 12, size - pad - 12],
        radius=84,
        outline=(255, 232, 168, 180),
        width=6,
    )

    # Compose Cookie Archer front-and-center with Yeast Orb crest glow
    cookie = sprites["cookie_archer"].resize((385, 385), Image.Resampling.LANCZOS)
    orb = sprites["yeast_orb"].resize((118, 118), Image.Resampling.LANCZOS)
    img.alpha_composite(cookie, (size // 2 - 192, size // 2 - 175))
    img.alpha_composite(orb, (size - 150, 44))
    return img


def install_platform_icons(app_icon: Image.Image) -> None:
    android_res = os.path.join(PROJECT_DIR, "android", "app", "src", "main", "res")
    mipmaps = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, px_size in mipmaps.items():
        d = os.path.join(android_res, folder)
        if os.path.isdir(d):
            resized = app_icon.resize((px_size, px_size), Image.Resampling.LANCZOS)
            resized.save(os.path.join(d, "ic_launcher.png"), "PNG")

    web_dir = os.path.join(PROJECT_DIR, "web")
    if os.path.isdir(web_dir):
        app_icon.resize((64, 64), Image.Resampling.LANCZOS).save(
            os.path.join(web_dir, "favicon.png"), "PNG"
        )
        icons_dir = os.path.join(web_dir, "icons")
        os.makedirs(icons_dir, exist_ok=True)
        for fname, sz in [
            ("Icon-192.png", 192),
            ("Icon-512.png", 512),
            ("Icon-maskable-192.png", 192),
            ("Icon-maskable-512.png", 512),
        ]:
            app_icon.resize((sz, sz), Image.Resampling.LANCZOS).save(
                os.path.join(icons_dir, fname), "PNG"
            )


def build_contact_sheet(sprites: dict[str, Image.Image], out_path: str) -> None:
    names = list(sprites.keys())
    cols = 5
    rows = math.ceil(len(names) / cols)
    cell = 200
    sheet = Image.new("RGBA", (cols * cell, rows * cell), (242, 232, 215, 255))
    draw = ImageDraw.Draw(sheet)

    # Checkerboard backdrop so transparency quality is immediately obvious
    for y in range(0, rows * cell, 20):
        for x in range(0, cols * cell, 20):
            c = (232, 218, 198, 255) if ((x // 20 + y // 20) % 2 == 0) else (246, 237, 224, 255)
            draw.rectangle([x, y, x + 20, y + 20], fill=c)

    for idx, name in enumerate(names):
        r, c = divmod(idx, cols)
        x0, y0 = c * cell, r * cell
        sp = sprites[name].resize((cell - 28, cell - 40), Image.Resampling.LANCZOS)
        sheet.alpha_composite(sp, (x0 + 14, y0 + 8))
        draw.rectangle([x0, y0 + cell - 26, x0 + cell, y0 + cell], fill=(48, 28, 18, 220))
        draw.text((x0 + 8, y0 + cell - 20), name, fill=(255, 245, 225, 255))
        draw.rectangle([x0, y0, x0 + cell - 1, y0 + cell - 1], outline=(140, 90, 56, 180))

    sheet.save(out_path, "PNG")


def main() -> None:
    processed: dict[str, Image.Image] = {}
    for name in SPRITES:
        src = find_source(name)
        print(f"Processing {name} <- {os.path.basename(src)}")
        raw = Image.open(src)
        clean = remove_magenta_background(raw, target_size=256)
        if name == "cinnamon_bomb":
            cpx = clean.load()
            for y in range(clean.height):
                for x in range(clean.width):
                    r, g, b, a = cpx[x, y]
                    if a > 0 and r > 150 and b > g and y < int(clean.height * 0.42):
                        # Shift rosy spark tint into warm golden flame
                        cpx[x, y] = (r, min(255, int(g * 0.7 + r * 0.25)), min(g, int(b * 0.35)), a)
        clean.save(os.path.join(OUT_IMAGES, f"{name}.png"), "PNG")
        processed[name] = clean

    print("Rendering rolling_pin.png ...")
    rp = create_rolling_pin_sprite(256)
    rp.save(os.path.join(OUT_IMAGES, "rolling_pin.png"), "PNG")
    processed["rolling_pin"] = rp

    print("Composing menu_hero.png ...")
    hero = create_menu_hero(processed)
    hero.save(os.path.join(OUT_IMAGES, "menu_hero.png"), "PNG")

    print("Composing app_icon.png and installing Android/Web icons ...")
    icon = create_app_icon(processed, 512)
    icon.save(os.path.join(OUT_IMAGES, "app_icon.png"), "PNG")
    install_platform_icons(icon)

    sheet_path = os.path.join(SCRATCH_DIR, "sprite_contact_sheet.png")
    build_contact_sheet(processed, sheet_path)
    hero.save(os.path.join(SCRATCH_DIR, "menu_hero_preview.png"), "PNG")
    icon.save(os.path.join(SCRATCH_DIR, "app_icon_preview.png"), "PNG")
    print(f"Done! Contact sheet written to {sheet_path}")


if __name__ == "__main__":
    main()
