"""Bina odaları (kabuk) ve istasyon eşyaları.

Kabuk: zemin, iki taş duvar ve binaya özgü süsler (1024 px, 6.6 birim).
İstasyon: odanın içine oyunda yerleştirilen tek eşya (320 px, 2.0625 birim).
İkisi de aynı ölçekte (~155 px/birim) ve aynı kamera açısıyla render edilir;
oyun istasyonları dünya koordinatından ekrana izdüşürerek odaya oturtur.

Çalıştırma:
  blender -b --python art/blender/rooms.py -- [bina ...]
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy  # noqa: E402

import common as C  # noqa: E402
import props as P  # noqa: E402

R = math.radians
ROOM_SCALE = 6.6
ROOM_TARGET = (0, 0, 0.55)
PROP_SCALE = 2.0625
PROP_TARGET = (0, 0, 0.55)


# ------------------------------------------------------------ istasyonlar

def st_well():
    P.pump("Pump", -0.1, 0.05)


def st_garden():
    C.box("BedFrame", (0.8, 0.55, 0.22), (0, 0, 0.11), C.mat("wood"), bevel=0.025)
    C.box("Soil", (0.7, 0.45, 0.05), (0, 0, 0.21), C.mat("soil"), bevel=0.01)
    for k, (x, y) in enumerate([(-0.22, -0.1), (0.0, 0.1), (0.22, -0.08), (-0.1, 0.12), (0.18, 0.13)]):
        C.cyl(f"Stem{k}", 0.012, 0.16, (x, y, 0.3), C.mat("leaf_dark"), verts=6)
        C.sphere(f"Leaf{k}", 0.09, (x, y, 0.4), C.mat("leaf"), scale=(1, 1, 0.8), segments=10)
        if k % 2 == 0:
            C.sphere(f"Fruit{k}", 0.035, (x + 0.05, y - 0.05, 0.36), C.mat("agate"), segments=8)
    # Toz geçirmez sera kemeri.
    for x in (-0.38, 0.38):
        C.torus(f"Hoop{x}", 0.27, 0.012, (x, 0, 0.22), C.mat("metal"), rot=(0, R(90), 0))


def st_scrapyard():
    C.box("Top", (0.75, 0.45, 0.06), (0, 0, 0.42), C.mat("wood"), bevel=0.015)
    for x in (-0.32, 0.32):
        for y in (-0.18, 0.18):
            C.box(f"Leg{x}{y}", (0.06, 0.06, 0.4), (x, y, 0.2), C.mat("wood_dark"))
    C.box("Vise", (0.12, 0.1, 0.1), (-0.25, -0.12, 0.5), C.mat("metal_dark", metallic=0.5), bevel=0.01)
    C.torus("Gear1", 0.09, 0.025, (0.1, 0.05, 0.47), C.mat("brass", rough=0.3, metallic=0.8))
    C.torus("Gear2", 0.06, 0.02, (0.22, -0.1, 0.47), C.mat("metal", metallic=0.6))
    # Altında hurda yığını.
    for k, (x, y, rz) in enumerate([(-0.15, 0.05, 20), (0.1, -0.05, -30), (0.0, 0.1, 60)]):
        C.box(f"Scrap{k}", (0.22, 0.12, 0.08), (x, y, 0.05 + k * 0.04), C.mat("rust" if k % 2 else "metal"),
              bevel=0.01, rot=(R(10), 0, R(rz)))


def st_warehouse():
    for x in (-0.36, 0.36):
        C.box(f"Post{x}", (0.06, 0.4, 0.9), (x, 0, 0.45), C.mat("wood_dark"))
    for k, z in enumerate((0.15, 0.45, 0.75)):
        C.box(f"Plank{k}", (0.78, 0.4, 0.04), (0, 0, z), C.mat("wood"), bevel=0.008)
        C.box(f"Box{k}", (0.22, 0.25, 0.18), (-0.18 + k * 0.1, 0, z + 0.11), C.mat("sand_dark"), bevel=0.015)
        C.sphere(f"Sack{k}", 0.11, (0.2 - k * 0.05, 0.02, z + 0.1), C.mat("sand"), scale=(1, 0.9, 0.85))


def st_barracks():
    C.cyl("Base", 0.2, 0.06, (0, 0, 0.03), C.mat("wood_dark"), verts=12)
    C.cyl("Pole", 0.03, 0.75, (0, 0, 0.4), C.mat("wood"), verts=8)
    C.cyl("Body", 0.16, 0.36, (0, 0, 0.58), C.mat("sand_dark"), verts=12)
    C.sphere("Head", 0.11, (0, 0, 0.86), C.mat("sand"), segments=10)
    C.cyl("Arms", 0.03, 0.55, (0, 0, 0.66), C.mat("wood"), rot=(0, R(90), 0), verts=8)
    C.cyl("Target", 0.11, 0.02, (0, -0.16, 0.6), C.mat("white"), rot=(R(90), 0, 0), verts=16)
    C.cyl("Bull", 0.05, 0.025, (0, -0.165, 0.6), C.mat("agate"), rot=(R(90), 0, 0), verts=12)


def st_refinery():
    C.box("Firebox", (0.5, 0.45, 0.22), (0, 0, 0.11), C.mat("stone_dark"), bevel=0.02)
    C.box("Fire", (0.2, 0.02, 0.1), (0, -0.23, 0.1), C.mat("fire", emission=5.0))
    C.cyl("Tank", 0.2, 0.45, (0, 0, 0.45), C.mat("metal", rough=0.45, metallic=0.6))
    C.sphere("Dome", 0.2, (0, 0, 0.67), C.mat("copper", rough=0.4, metallic=0.6), scale=(1, 1, 0.55))
    C.cyl("Pipe", 0.03, 0.4, (0.15, 0, 0.82), C.mat("copper", metallic=0.6), rot=(0, R(60), 0), verts=8)
    for k in range(3):
        C.torus(f"Coil{k}", 0.09, 0.02, (0.32, 0, 0.62 - k * 0.1), C.mat("copper", metallic=0.6))
    C.cyl("Jug", 0.07, 0.14, (0.32, -0.05, 0.07), C.mat("dust"), verts=10)


STATIONS = {
    "well": st_well,
    "garden": st_garden,
    "scrapyard": st_scrapyard,
    "warehouse": st_warehouse,
    "barracks": st_barracks,
    "refinery": st_refinery,
}


# ------------------------------------------------------------ oda kabukları

def shell_base(arch=True):
    P.floor()
    P.wall("BackWall", 4.2, "x", 2.0)
    P.wall("LeftWall", 4.2, "y", -2.0)
    if arch:
        P.arch("LeftArch", (-1.98, 0.0), 0.55, 0.7, "y")


def deco_hq():
    # Masa, sandalye, sancak, harita masası.
    C.box("Desk", (1.3, 0.6, 0.08), (0.1, 0.6, 0.62), C.mat("wood"), bevel=0.02)
    C.box("DeskBody", (1.2, 0.5, 0.56), (0.1, 0.62, 0.3), C.mat("wood_dark"), bevel=0.02)
    C.box("Chair", (0.4, 0.4, 0.45), (0.1, 1.25, 0.22), C.mat("agate"), bevel=0.04)
    C.box("ChairBack", (0.42, 0.1, 0.5), (0.1, 1.45, 0.65), C.mat("agate"), bevel=0.03)
    C.box("Papers", (0.25, 0.18, 0.02), (-0.2, 0.55, 0.67), C.mat("white"), rot=(0, 0, R(15)))
    C.cyl("Lamp", 0.05, 0.25, (0.5, 0.7, 0.78), C.mat("brass", metallic=0.7), verts=8)
    C.sphere("LampHead", 0.09, (0.5, 0.7, 0.92), C.mat("fire", emission=2.0), segments=10)
    C.box("Banner", (0.7, 0.04, 1.0), (0.1, 1.84, 1.0), C.mat("agate"), bevel=0.01)
    C.sphere("Emblem", 0.15, (0.1, 1.81, 1.1), C.mat("brass", metallic=0.8), scale=(1, 0.2, 1))
    C.box("MapTable", (0.9, 0.7, 0.06), (-0.9, -0.5, 0.5), C.mat("wood"), bevel=0.02)
    C.box("MapTableLeg", (0.7, 0.5, 0.47), (-0.9, -0.5, 0.24), C.mat("wood_dark"))
    C.box("Map", (0.7, 0.5, 0.01), (-0.9, -0.5, 0.54), C.mat("sand"), rot=(0, 0, R(-8)))
    C.box("MapRoad", (0.5, 0.03, 0.012), (-0.9, -0.5, 0.546), C.mat("agate"), rot=(0, 0, R(25)))
    P.kilim(0.4, -0.9)
    P.barrel("HqBarrel", 1.6, 1.6, color="tile")


def deco_well():
    C.box("Trough", (0.4, 1.6, 0.3), (-1.65, -0.4, 0.15), C.mat("stone_dark"), bevel=0.03)
    C.box("TroughWater", (0.3, 1.5, 0.02), (-1.65, -0.4, 0.29), C.mat("water", rough=0.1))
    P.barrel("B1", 1.65, 1.65)


def deco_garden():
    for k in range(6):
        C.box(f"Vine{k}", (0.5, 0.06, 0.35), (-1.5 + k * 0.6, 1.86, 0.5 + (k % 2) * 0.35), C.mat("leaf"),
              bevel=0.05)
    C.cyl("Can", 0.1, 0.18, (1.65, -1.55, 0.09), C.mat("tile", metallic=0.4), verts=12)
    C.box("Sack", (0.3, 0.25, 0.3), (1.65, 1.6, 0.15), C.mat("sand_dark"), bevel=0.06)


def deco_scrapyard():
    for k, (x, y, rz) in enumerate([(1.55, 1.55, 10), (1.65, 1.2, 40), (1.4, 1.7, -20), (1.6, 1.45, 70)]):
        C.box(f"Pile{k}", (0.35, 0.2, 0.12), (x, y, 0.08 + k * 0.08), C.mat("rust" if k % 2 else "metal"),
              bevel=0.02, rot=(R(12), R(5), R(rz)))
    C.cyl("Tire", 0.22, 0.12, (-1.55, -1.55, 0.06), C.mat("black"), verts=16)


def deco_warehouse():
    for k in range(3):
        C.sphere(f"Sack{k}", 0.2, (1.55, 1.55 - k * 0.35, 0.18), C.mat("sand_dark"), scale=(1, 0.9, 0.9))
    P.crate("Cr1", -1.55, -1.5)
    P.crate("Cr2", -1.55, -1.5, s=0.3, z=0.4, rz=R(20))


def deco_barracks():
    C.box("Rack", (1.4, 0.08, 0.06), (0.0, 1.86, 1.0), C.mat("wood"))
    for k in range(4):
        C.box(f"Rifle{k}", (0.06, 0.04, 0.7), (-0.5 + k * 0.33, 1.83, 0.7), C.mat("metal_dark"), rot=(0, R(8), 0))
    C.box("Sandbags", (0.9, 0.3, 0.25), (1.4, -1.5, 0.13), C.mat("sand_dark"), bevel=0.08)


def deco_refinery():
    P.barrel("RB1", 1.6, 1.6)
    P.barrel("RB2", 1.25, 1.65, color="agate")
    P.barrel("RB3", 1.6, 1.25, color="metal")
    C.cyl("WallPipe", 0.05, 4.0, (0, 1.85, 1.3), C.mat("copper", metallic=0.6), rot=(0, R(90), 0), verts=10)


DECOS = {
    "hq": deco_hq,
    "well": deco_well,
    "garden": deco_garden,
    "scrapyard": deco_scrapyard,
    "warehouse": deco_warehouse,
    "barracks": deco_barracks,
    "refinery": deco_refinery,
}


def ruin():
    """Henüz kurulmamış bina: yıkık duvarlar ve moloz."""
    C.box("FloorBase", (4.2, 4.2, 0.2), (0, 0, -0.1), C.mat("stone_dark"), bevel=0.03)
    C.box("Sand", (4.0, 4.0, 0.04), (0, 0, 0.02), C.mat("sand_dark"))
    for k in range(6):
        h = 0.25 + (k * 37 % 5) * 0.12
        C.box(f"Wb{k}", (0.65, 0.28, h), (-1.7 + k * 0.7, 2.0, h / 2), C.mat("stone"), bevel=0.03)
        C.box(f"Wl{k}", (0.28, 0.65, h * 0.8), (-2.0, -1.7 + k * 0.7, h * 0.4), C.mat("stone"), bevel=0.03)
    for k, (x, y) in enumerate([(0.3, 0.4), (-0.6, -0.3), (0.9, -0.8), (-0.2, 1.1), (1.2, 0.6)]):
        C.box(f"Rubble{k}", (0.3, 0.22, 0.16), (x, y, 0.1), C.mat("stone_dark" if k % 2 else "stone"),
              bevel=0.04, rot=(R(10), R(k * 7), R(k * 33)))
    C.box("Plank1", (1.0, 0.1, 0.05), (0.2, -0.2, 0.08), C.mat("wood"), rot=(0, 0, R(30)))


def render_scene(build_fn, path, scale, target, res, thick):
    scene = C.reset()
    build_fn()
    C.outline(scene, thickness=thick)
    C.sun()
    C.iso_camera(scene, ortho_scale=scale, target=target, res=res)
    C.render(path)


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    names = argv or list(DECOS)
    out = C.OUT
    for name in names:
        if name == "ruin":
            render_scene(ruin, os.path.join(out, "rooms", "ruin.png"), ROOM_SCALE, ROOM_TARGET, (1024, 1024), 1.6)
            continue
        render_scene(lambda: (shell_base(arch=name != "hq"), DECOS[name]()),
                     os.path.join(out, "rooms", f"{name}.png"), ROOM_SCALE, ROOM_TARGET, (1024, 1024), 1.6)
        if name in STATIONS:
            render_scene(STATIONS[name], os.path.join(out, "stations", f"{name}.png"),
                         PROP_SCALE, PROP_TARGET, (320, 320), 1.3)


main()
