"""生成鸿蒙工程所需的图片资源：应用图标、启动图标。

运行：python tools/gen_assets.py
"""
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MEDIA_ENTRY = os.path.join(ROOT, 'entry', 'src', 'main', 'resources', 'base', 'media')
MEDIA_APP = os.path.join(ROOT, 'AppScope', 'resources', 'base', 'media')
SRC_BG = os.path.join(os.path.dirname(ROOT), 'background.png')

# 无人机几何（源自 drone-icon-black.svg 的 1080x1080 视图）
ROTORS = [(372, 438, 112, 8), (706, 438, 112, 8)]
MOTORS = [(356, 438, 32, 52, 9), (690, 438, 32, 52, 9)]
BODY = (356, 486, 724, 522, 18)          # 机身主梁
BELLY = (570, 508, 634, 572, 16)         # 中部载荷舱
GEARS = [((470, 518), (440, 665)), ((610, 518), (640, 665))]

# 无人机艺术的包围盒，用于居中缩放
BBOX = (255, 425, 825, 680)


def draw_drone(draw, color, scale, offset, width_scale=1.0):
    """在给定画布上绘制无人机剪影（白色/黑色）。"""
    ox, oy = offset

    def tx(x, y):
        return (ox + (x - BBOX[0]) * scale, oy + (y - BBOX[1]) * scale)

    stroke = max(1, int(24 * scale * width_scale))
    for (x1, y1), (x2, y2) in GEARS:
        draw.line([tx(x1, y1), tx(x2, y2)], fill=color, width=stroke, joint='curve')
        r = stroke / 2.0
        for (px, py) in (tx(x1, y1), tx(x2, y2)):
            draw.ellipse([px - r, py - r, px + r, py + r], fill=color)

    for cx, cy, rx, ry in ROTORS:
        x0, y0 = tx(cx - rx, cy - ry)
        x1, y1 = tx(cx + rx, cy + ry)
        draw.ellipse([x0, y0, x1, y1], fill=color)

    for x, y, w, h, r in MOTORS:
        x0, y0 = tx(x, y)
        x1, y1 = tx(x + w, y + h)
        draw.rounded_rectangle([x0, y0, x1, y1], radius=r * scale, fill=color)

    x, y, x2, y2, r = BODY
    x0, y0 = tx(x, y)
    x1, y1 = tx(x2, y2)
    draw.rounded_rectangle([x0, y0, x1, y1], radius=r * scale, fill=color)

    x, y, x2, y2, r = BELLY
    x0, y0 = tx(x, y)
    x1, y1 = tx(x2, y2)
    draw.rounded_rectangle([x0, y0, x1, y1], radius=r * scale, fill=color)


def gradient(size, c0, c1):
    base = Image.new('RGB', (size, size), c0)
    top = Image.new('RGB', (size, size), c1)
    mask = Image.new('L', (size, size))
    px = mask.load()
    for y in range(size):
        for x in range(size):
            t = (x + y) / (2.0 * (size - 1))
            px[x, y] = int(255 * t)
    base.paste(top, (0, 0), mask)
    return base


def make_icon(size, bg=True, pad_ratio=0.20):
    ss = 4
    canvas = size * ss
    if bg:
        img = gradient(canvas, (30, 111, 232), (59, 156, 246))
    else:
        img = Image.new('RGBA', (canvas, canvas), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    bw = BBOX[2] - BBOX[0]
    bh = BBOX[3] - BBOX[1]
    usable = canvas * (1 - 2 * pad_ratio)
    scale = min(usable / bw, usable / bh)
    w = bw * scale
    h = bh * scale
    offset = ((canvas - w) / 2.0, (canvas - h) / 2.0)
    draw_drone(draw, (255, 255, 255, 255), scale, offset)

    img = img.resize((size, size), Image.LANCZOS)
    return img


def main():
    os.makedirs(MEDIA_ENTRY, exist_ok=True)
    os.makedirs(MEDIA_APP, exist_ok=True)

    icon = make_icon(1024)
    icon.save(os.path.join(MEDIA_APP, 'app_icon.png'))
    icon.save(os.path.join(MEDIA_ENTRY, 'app_icon.png'))

    start = make_icon(512)
    start.save(os.path.join(MEDIA_ENTRY, 'startIcon.png'))

    if os.path.exists(SRC_BG):
        bg = Image.open(SRC_BG).convert('RGB')
        bg.save(os.path.join(MEDIA_ENTRY, 'background.png'), optimize=True)

    print('assets written to', MEDIA_ENTRY)


if __name__ == '__main__':
    main()