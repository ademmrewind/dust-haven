"""Render'ları uygulamanın kullanacağı boyutlara küçültüp app/assets/images'a koyar.

  python art/tools/pack.py

Karakter sayfası düzeni (app/lib/scene/sprites.dart ile aynı olmalı):
  satırlar: idle_ur, idle_dl, walk_ur, walk_dl, shoot_ur, shoot_dl,
            hurt_ur, hurt_dl, death_ur, death_dl
  sütunlar: kare (en fazla 8), kare boyutu 160 px.
"""
import os

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
RENDERS = os.path.normpath(os.path.join(HERE, "..", "renders"))
ASSETS = os.path.normpath(os.path.join(HERE, "..", "..", "app", "assets", "images"))

ROWS = [f"{a}_{d}" for a in ("idle", "walk", "shoot", "hurt", "death") for d in ("ur", "dl")]
FRAME = 160
OUTFITS = ["hanci", "guardian", "raider", "marksman", "medic", "engineer",
           "akinci", "akinci_heavy", "akinci_sniper"]
ROOMS = ["hq", "well", "garden", "scrapyard", "warehouse", "barracks", "refinery", "ruin"]
STATIONS = ["well", "garden", "scrapyard", "warehouse", "barracks", "refinery"]
ROOM_PX = 640
STATION_PX = 200


def shrink(src, size):
    return Image.open(src).convert("RGBA").resize((size, size), Image.LANCZOS)


def pack_chars():
    os.makedirs(os.path.join(ASSETS, "chars"), exist_ok=True)
    for o in OUTFITS:
        sheet = Image.new("RGBA", (FRAME * 8, FRAME * len(ROWS)), (0, 0, 0, 0))
        for r, row in enumerate(ROWS):
            i = 0
            while True:
                p = os.path.join(RENDERS, o, f"{row}_{i}.png")
                if not os.path.exists(p):
                    break
                sheet.alpha_composite(shrink(p, FRAME), (i * FRAME, r * FRAME))
                i += 1
            assert i > 0, (o, row)
        sheet.save(os.path.join(ASSETS, "chars", f"{o}.png"), optimize=True)


def pack_rooms():
    for sub, names, px in (("rooms", ROOMS, ROOM_PX), ("stations", STATIONS, STATION_PX)):
        os.makedirs(os.path.join(ASSETS, sub), exist_ok=True)
        for n in names:
            shrink(os.path.join(RENDERS, sub, f"{n}.png"), px).save(
                os.path.join(ASSETS, sub, f"{n}.png"), optimize=True)


def pack_portraits():
    os.makedirs(os.path.join(ASSETS, "portraits"), exist_ok=True)
    for o in OUTFITS:
        shrink(os.path.join(RENDERS, "portraits", f"{o}.png"), 256).save(
            os.path.join(ASSETS, "portraits", f"{o}.png"), optimize=True)


pack_chars()
pack_rooms()
pack_portraits()
total = sum(os.path.getsize(os.path.join(dp, f)) for dp, _, fs in os.walk(ASSETS) for f in fs)
print(f"PACKED {ASSETS} {total / 1e6:.1f} MB")
