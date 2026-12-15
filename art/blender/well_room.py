"""Kuyu odası denemesi: kervansaray taşından kesit oda, içinde 3 pompa.

Çalıştırma:
  blender -b --python art/blender/well_room.py
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common as C  # noqa: E402

R = math.radians


def floor():
    C.box("FloorBase", (4.2, 4.2, 0.2), (0, 0, -0.1), C.mat("stone_dark"), bevel=0.03)
    n = 8
    s = 4.0 / n
    for i in range(n):
        for j in range(n):
            m = C.mat("sand") if (i + j) % 2 == 0 else C.mat("stone")
            C.box(f"Tile{i}_{j}", (s * 0.96, s * 0.96, 0.04),
                  (-2 + s * (i + 0.5), -2 + s * (j + 0.5), 0.02), m, bevel=0.012)


def wall(name, length, axis, offset, height=1.7, thick=0.28):
    """Taş blok örgülü kesit duvar. axis='x' arka duvar, 'y' sol duvar."""
    rows = 4
    bh = height / rows
    for r in range(rows):
        nblocks = 5
        bl = length / nblocks
        shift = (bl / 2) if r % 2 else 0
        for k in range(nblocks + (1 if r % 2 else 0)):
            start = -length / 2 + k * bl - shift
            end = min(start + bl, length / 2)
            start = max(start, -length / 2)
            if end - start < 0.05:
                continue
            c = (start + end) / 2
            m = C.mat("stone") if (r + k) % 3 else C.mat("sand_dark")
            size = ((end - start) * 0.97, thick, bh * 0.94) if axis == "x" else (thick, (end - start) * 0.97, bh * 0.94)
            loc = (c, offset, bh * (r + 0.5)) if axis == "x" else (offset, c, bh * (r + 0.5))
            C.box(f"{name}_b{r}_{k}", size, loc, m, bevel=0.025)
    # Çini şeridi ve üst kapak.
    stripe = (length, thick + 0.04, 0.12) if axis == "x" else (thick + 0.04, length, 0.12)
    sloc = (0, offset, height * 0.78) if axis == "x" else (offset, 0, height * 0.78)
    C.box(f"{name}_tiles", stripe, sloc, C.mat("tile", rough=0.4), bevel=0.01)
    cap = (length + 0.1, thick + 0.1, 0.1) if axis == "x" else (thick + 0.1, length + 0.1, 0.1)
    cloc = (0, offset, height + 0.05) if axis == "x" else (offset, 0, height + 0.05)
    C.box(f"{name}_cap", cap, cloc, C.mat("stone_dark"), bevel=0.02)


def arch(name, center, width, height, axis):
    """Duvara gömülü sivri kemer (koyu niş)."""
    x, y = center
    depth = 0.32
    if axis == "x":
        C.box(f"{name}_niche", (width, depth, height), (x, y, height / 2 + 0.02), C.mat("shadow"), bevel=0.0)
        C.cyl(f"{name}_top", width / 2, depth, (x, y, height + 0.02), C.mat("shadow"), rot=(R(90), 0, 0), verts=24)
        C.box(f"{name}_key", (0.16, depth + 0.06, 0.18), (x, y, height + width / 2 + 0.06), C.mat("tile", rough=0.4))
    else:
        C.box(f"{name}_niche", (depth, width, height), (x, y, height / 2 + 0.02), C.mat("shadow"), bevel=0.0)
        C.cyl(f"{name}_top", width / 2, depth, (x, y, height + 0.02), C.mat("shadow"), rot=(0, R(90), 0), verts=24)


def pump(name, x, y, rot_z=0.0):
    root = C.empty(name, (x, y, 0))
    parts = [
        C.box(f"{name}_base", (0.55, 0.45, 0.16), (x, y, 0.08), C.mat("metal_dark"), bevel=0.03),
        C.cyl(f"{name}_tank", 0.2, 0.62, (x, y, 0.47), C.mat("copper", rough=0.45, metallic=0.6)),
        C.torus(f"{name}_ring1", 0.205, 0.025, (x, y, 0.3), C.mat("brass", rough=0.35, metallic=0.8)),
        C.torus(f"{name}_ring2", 0.205, 0.025, (x, y, 0.64), C.mat("brass", rough=0.35, metallic=0.8)),
        C.sphere(f"{name}_dome", 0.2, (x, y, 0.78), C.mat("copper", rough=0.45, metallic=0.6), scale=(1, 1, 0.6)),
        C.cyl(f"{name}_spout", 0.05, 0.42, (x + 0.24, y - 0.05, 0.62), C.mat("metal"), rot=(0, R(90), 0), verts=10),
        C.cyl(f"{name}_spout_down", 0.05, 0.16, (x + 0.43, y - 0.05, 0.55), C.mat("metal"), verts=10),
        C.box(f"{name}_lever", (0.06, 0.06, 0.55), (x - 0.18, y + 0.05, 0.98), C.mat("wood_dark"),
              rot=(0, R(-35), 0)),
        C.sphere(f"{name}_knob", 0.06, (x - 0.33, y + 0.05, 1.2), C.mat("agate")),
        # Yamalı sac plaka: hurdadan onarılmış görünüm.
        C.box(f"{name}_patch", (0.16, 0.02, 0.14), (x + 0.02, y - 0.205, 0.44), C.mat("rust"), bevel=0.005,
              rot=(0, R(8), 0)),
        # Kova ve su.
        C.cyl(f"{name}_bucket", 0.14, 0.2, (x + 0.43, y - 0.05, 0.1), C.mat("wood"), verts=14),
        C.cyl(f"{name}_water", 0.12, 0.02, (x + 0.43, y - 0.05, 0.19), C.mat("water", rough=0.1), verts=14),
    ]
    for p in parts:
        C.parent(p, root)
    root.rotation_euler = (0, 0, rot_z)
    return root


def barrel(name, x, y, color="rust"):
    C.cyl(f"{name}", 0.18, 0.5, (x, y, 0.25), C.mat(color, rough=0.6, metallic=0.3), verts=16)
    C.torus(f"{name}_r1", 0.185, 0.018, (x, y, 0.12), C.mat("metal_dark"))
    C.torus(f"{name}_r2", 0.185, 0.018, (x, y, 0.38), C.mat("metal_dark"))
    C.cyl(f"{name}_lid", 0.16, 0.02, (x, y, 0.505), C.mat("metal"), verts=16)


def crate(name, x, y, s=0.4, z=0.0, rz=0.0):
    C.box(name, (s, s, s), (x, y, z + s / 2), C.mat("wood"), bevel=0.02, rot=(0, 0, rz))
    C.box(f"{name}_band", (s + 0.01, s * 0.2, s + 0.01), (x, y, z + s / 2), C.mat("wood_dark"), bevel=0.005,
          rot=(0, 0, rz))


def kilim(x, y):
    """Kilim desenli halı (Anadolu motifi)."""
    C.box("Kilim", (1.5, 0.95, 0.02), (x, y, 0.05), C.mat("agate"), bevel=0.005)
    C.box("Kilim_in", (1.3, 0.75, 0.022), (x, y, 0.052), C.mat("sand"), bevel=0.003)
    for k in range(5):
        cx = x - 0.5 + k * 0.25
        C.box(f"Kilim_d{k}", (0.12, 0.12, 0.024), (cx, y, 0.054), C.mat("tile" if k % 2 else "rust"),
              rot=(0, 0, R(45)))
    for k in range(7):
        C.box(f"Kilim_f{k}", (0.02, 0.06, 0.01), (x - 0.75 + k * 0.25 - 0.0, y - 0.5, 0.05), C.mat("sand"))


def build():
    scene = C.reset()
    floor()
    wall("BackWall", 4.2, "x", 2.0)
    wall("LeftWall", 4.2, "y", -2.0)
    arch("BackArch", (-0.2, 1.98), 0.7, 0.95, "x")
    arch("LeftArch", (-1.98, 0.6), 0.55, 0.7, "y")
    pump("Pump1", -1.15, 1.3)
    pump("Pump2", 0.55, 1.3)
    pump("Pump3", -1.25, -0.35, rot_z=math.radians(-90))
    barrel("Barrel1", 1.6, 1.55)
    barrel("Barrel2", 1.25, 1.65, color="tile")
    crate("Crate1", -1.55, -1.5)
    crate("Crate2", -1.55, -1.5, s=0.3, z=0.4, rz=R(20))
    kilim(0.5, -0.6)
    C.outline(scene)
    C.sun()
    C.iso_camera(scene, ortho_scale=6.6, target=(0, 0, 0.55))
    C.render(os.path.join(C.OUT, "well_room.png"))


build()
