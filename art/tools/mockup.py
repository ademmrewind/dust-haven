"""Deneme render'larından hareketli önizlemeler üretir (yalnızca bakmak için).

  python art/tools/mockup.py

Çıktılar art/renders/ altında:
  room_worker.gif  - Kuyu odasında yürüyen ve pompaya giden işçi
  battle.gif       - 3 Hancı ile 3 Akıncının çatışması
"""
import os

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
R = os.path.normpath(os.path.join(HERE, "..", "renders"))

# Oda render'ı: 6.6 birim / 1024 px; karakter: 1.9 birim / 256 px.
ROOM_PPU = 1024 / 6.6
CHAR_PPU = 256 / 1.9
SCALE = ROOM_PPU / CHAR_PPU


def frame(outfit, anim, d, i, scale=SCALE):
    im = Image.open(os.path.join(R, outfit, f"{anim}_{d}_{i}.png")).convert("RGBA")
    if scale != 1:
        im = im.resize((round(im.width * scale), round(im.height * scale)), Image.LANCZOS)
    return im


def count(outfit, anim, d):
    n = 0
    while os.path.exists(os.path.join(R, outfit, f"{anim}_{d}_{n}.png")):
        n += 1
    return n


def paste_center(canvas, sprite, x, y):
    """Sprite'ın ayak noktası (alt-orta, %80 yükseklik) x,y'ye gelir."""
    canvas.alpha_composite(sprite, (round(x - sprite.width / 2), round(y - sprite.height * 0.80)))


def room_worker():
    room = Image.open(os.path.join(R, "well_room.png")).convert("RGBA")
    bg = Image.new("RGBA", room.size, (244, 230, 200, 255))
    bg.alpha_composite(room)
    frames = []
    walk_n = count("hanci", "walk", "ur")
    steps = 24
    start = (420, 760)
    # Yukarı-sağa 2:1 izometrik yürüyüş, sonra pompanın başında ateşsiz bekleme.
    for t in range(steps):
        f = bg.copy()
        x = start[0] + t * 9
        y = start[1] - t * 4.5
        # İkinci işçi pompada çalışıyor.
        paste_center(f, frame("hanci", "idle", "dl", t % count("hanci", "idle", "dl")), 360, 560)
        paste_center(f, frame("hanci", "walk", "ur", t % walk_n), x, y)
        frames.append(f.resize((640, 640), Image.LANCZOS))
    out = os.path.join(R, "room_worker.gif")
    frames[0].save(out, save_all=True, append_images=frames[1:], duration=90, loop=0, disposal=2)
    print("GIF", out)


def ground(size):
    w, h = size
    g = Image.new("RGBA", size, (196, 99, 58, 255))
    d = ImageDraw.Draw(g)
    tw, th = 120, 60
    for row in range(-2, h // (th // 2) + 3):
        for col in range(-2, w // tw + 3):
            cx = col * tw + (tw // 2 if row % 2 else 0)
            cy = row * th // 2
            color = (232, 211, 168, 255) if (row + col) % 3 else (216, 194, 154, 255)
            d.polygon([(cx, cy - th // 2), (cx + tw // 2, cy), (cx, cy + th // 2), (cx - tw // 2, cy)],
                      fill=color, outline=(201, 174, 126, 255))
    return g


def battle():
    size = (900, 700)
    base = ground(size)
    shoot_n = count("hanci", "shoot", "ur")
    s = 1.15
    # Oyuncu aşağı-solda yukarı-sağa, düşman yukarı-sağda aşağı-sola bakar.
    mine = [(200, 560), (320, 620), (110, 470)]
    foes = [(640, 300), (760, 360), (560, 220)]
    frames = []
    for t in range(18):
        f = base.copy()
        for k, (x, y) in enumerate(foes):
            i = (t + k * 2) % shoot_n
            paste_center(f, frame("akinci", "shoot", "dl", i, s), x, y)
        for k, (x, y) in enumerate(mine):
            i = (t + k * 2 + 3) % shoot_n
            paste_center(f, frame("hanci", "shoot", "ur", i, s), x, y)
        frames.append(f)
    out = os.path.join(R, "battle.gif")
    frames[0].save(out, save_all=True, append_images=frames[1:], duration=110, loop=0, disposal=2)
    frames[3].save(os.path.join(R, "battle_still.png"))
    print("GIF", out)


room_worker()
battle()
