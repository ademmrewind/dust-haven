"""Render karelerini tek bir sprite sayfasında birleştirir.

Kullanım:
  python art/tools/sheet.py <klasör> <çıktı.png> [--preview]

Her satır bir animasyon + yön (örn. walk_ur), her sütun bir kare.
--preview: kareleri açık zemin üstüne, satır adlarıyla birlikte çizer
(yalnızca bakmak için; oyun şeffaf sayfayı kullanır).
"""
import os
import re
import sys

from PIL import Image, ImageDraw

ORDER = ["idle", "walk", "shoot", "hurt", "death"]


def collect(folder):
    rows = {}
    for f in os.listdir(folder):
        m = re.match(r"(\w+?)_(ur|dl)_(\d+)\.png$", f)
        if m:
            rows.setdefault(f"{m[1]}_{m[2]}", []).append((int(m[3]), os.path.join(folder, f)))
    def key(k):
        a, d = k.rsplit("_", 1)
        return (ORDER.index(a) if a in ORDER else 99, d)
    return {k: [p for _, p in sorted(v)] for k, v in sorted(rows.items(), key=lambda kv: key(kv[0]))}


def main():
    folder, out = sys.argv[1], sys.argv[2]
    preview = "--preview" in sys.argv
    rows = collect(folder)
    first = Image.open(next(iter(rows.values()))[0])
    w, h = first.size
    cols = max(len(v) for v in rows.values())
    label = 90 if preview else 0
    sheet = Image.new("RGBA", (label + cols * w, len(rows) * h), (232, 211, 168, 255) if preview else (0, 0, 0, 0))
    draw = ImageDraw.Draw(sheet)
    for r, (name, frames) in enumerate(rows.items()):
        if preview:
            draw.text((6, r * h + h // 2), name, fill=(42, 29, 23, 255))
        for c, p in enumerate(frames):
            im = Image.open(p).convert("RGBA")
            sheet.alpha_composite(im, (label + c * w, r * h))
    sheet.save(out)
    print("SHEET", out, sheet.size, list(rows))


main()
