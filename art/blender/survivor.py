"""Tıknaz hayatta kalan karakteri: eklemli model + bekleme, yürüme, ateş etme.

Her animasyonun her karesi iki yönden render edilir:
  ur: yukarı-sağa bakar (oyuncu tarafı, savaşta aşağıda durur)
  dl: aşağı-sola bakar (düşman tarafı, savaşta yukarıda durur)
Çıktı: art/renders/survivor/<anim>_<yön>_<kare>.png

Çalıştırma:
  blender -b --python art/blender/survivor.py -- [kıyafet]
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy  # noqa: E402

import common as C  # noqa: E402

R = math.radians

# Kıyafet takımları: aynı iskelete farklı renkler (oyuncu / düşman / kahraman).
OUTFITS = {
    # İşçi ve genel Hancı.
    "hanci": dict(jacket="cloth", pants="wood_dark", scarf="tile", hat="rust", boots="ink"),
    # Kahraman sınıfları (oyuncu tarafı).
    "guardian": dict(jacket="metal_dark", pants="shadow", scarf="tile", hat="metal", boots="ink"),
    "raider": dict(jacket="wood", pants="wood_dark", scarf="brass", hat="dust", boots="ink"),
    "marksman": dict(jacket="cloth_dark", pants="sand_dark", scarf="sand", hat="cloth", boots="wood_dark"),
    "medic": dict(jacket="white", pants="stone_dark", scarf="agate", hat="white", boots="wood_dark"),
    "engineer": dict(jacket="dust", pants="metal_dark", scarf="tile_light", hat="brass", boots="ink"),
    # Kahramanlar (her biri kendi görünüşüyle). Seçenekler:
    #   hat: beanie | cap | helmet | firehelmet | hood | headscarf | wide | crest | none
    #   hair: renk (uzun saç için long=True), mustache / beard: renk
    #   mask: ağız maskesi; goggles; glow: parlayan gözler
    #   shield, medbag, wrench, cape (renk), pads, scope, fan
    "kazim": dict(jacket="tile", pants="shadow", scarf="sand", hat="shadow", boots="ink",
                  style="cap", mask=False, mustache="black", shield=True),
    "nazli": dict(jacket="cloth", pants="wood_dark", scarf="agate", hat="agate", boots="wood_dark",
                  style="none", hair="wood_dark", long=True, mask=False, goggles=False, scope=True),
    "ferit": dict(jacket="wood", pants="shadow", scarf="brass", hat="agate", boots="ink",
                  style="helmet", mask=True),
    "gul": dict(jacket="white", pants="stone_dark", scarf="agate", hat="leaf", boots="wood_dark",
                style="headscarf", mask=False, goggles=False, medbag=True),
    "ayten": dict(jacket="agate", pants="shadow", scarf="brass", hat="brass", boots="ink",
                  style="firehelmet", hair="rust", long=True, mask=False, goggles=False, shield=True),
    "selim": dict(jacket="water", pants="metal_dark", scarf="tile", hat="tile", boots="ink",
                  style="cap", mask=False, mustache="wood_dark", wrench=True),
    "zeynep": dict(jacket="black", pants="shadow", scarf="brass", hat="brass", boots="ink",
                   style="none", hair="rust", long=True, mask=True, goggles=True),
    "defne": dict(jacket="sand", pants="sand_dark", scarf="tile", hat="sand_dark", boots="wood_dark",
                  style="wide", hair="black", long=True, mask=False, goggles=False, scope=True),
    "haluk": dict(jacket="white", pants="metal_dark", scarf="tile", hat="white", boots="ink",
                  style="none", hair="stone", mask=False, goggles=False, beard="stone", medbag=True),
    "ali": dict(jacket="dust", pants="metal_dark", scarf="tile_light", hat="tile", boots="ink",
                style="none", hair="black", mask=False, goggles=True, wrench=True, fan=True),
    "mert": dict(jacket="shadow", pants="black", scarf="agate", hat="brass", boots="ink",
                 style="crest", mask=False, goggles=False, beard="black", cape="agate", pads=True),
    "sema": dict(jacket="stone_dark", pants="shadow", scarf="white", hat="stone", boots="ink",
                 style="hood", mask=True, goggles=False, glow=True, cape="stone", scope=True),
    # Düşmanlar.
    "akinci": dict(jacket="rust", pants="shadow", scarf="agate", hat="black", boots="ink"),
    "akinci_heavy": dict(jacket="black", pants="shadow", scarf="agate", hat="metal_dark", boots="ink"),
    "akinci_sniper": dict(jacket="shadow", pants="rust", scarf="dust", hat="rust", boots="ink"),
}


def build(outfit):
    o = OUTFITS[outfit]
    root = C.empty("Root")
    hips = C.empty("Hips", (0, 0, 0.36))
    C.parent(hips, root)

    def legs(side, x):
        pivot = C.empty(f"Leg{side}", (x, 0, 0.36))
        C.parent(pivot, hips)
        parts = [
            C.box(f"Thigh{side}", (0.15, 0.17, 0.2), (x, 0, 0.25), C.mat(o["pants"]), bevel=0.03),
            C.box(f"Boot{side}", (0.17, 0.24, 0.14), (x, -0.03, 0.07), C.mat(o["boots"]), bevel=0.035),
        ]
        for p in parts:
            C.parent(p, pivot)
        return pivot

    leg_l = legs("L", -0.1)
    leg_r = legs("R", 0.1)

    torso = C.empty("Torso", (0, 0, 0.38))
    C.parent(torso, hips)
    tparts = [
        C.box("Body", (0.42, 0.28, 0.34), (0, 0, 0.56), C.mat(o["jacket"]), bevel=0.06),
        C.box("Belt", (0.44, 0.3, 0.06), (0, 0, 0.41), C.mat("wood_dark"), bevel=0.02),
        C.box("Buckle", (0.08, 0.02, 0.05), (0, -0.155, 0.41), C.mat("brass", rough=0.3, metallic=0.8)),
        C.box("Pouch", (0.1, 0.06, 0.08), (0.14, -0.16, 0.47), C.mat("wood"), bevel=0.015),
        C.box("Strap", (0.06, 0.3, 0.38), (-0.06, 0, 0.58), C.mat("wood_dark"), bevel=0.01,
              rot=(0, R(35), 0)),
        C.box("Pack", (0.32, 0.14, 0.26), (0, 0.19, 0.6), C.mat("sand_dark"), bevel=0.04),
        C.cyl("Roll", 0.06, 0.34, (0, 0.2, 0.77), C.mat(o["scarf"]), rot=(0, R(90), 0)),
    ]
    if o.get("medbag"):
        tparts += [
            C.box("Medbag", (0.2, 0.1, 0.16), (-0.2, -0.12, 0.44), C.mat("white"), bevel=0.02),
            C.box("CrossV", (0.03, 0.02, 0.1), (-0.2, -0.175, 0.44), C.mat("agate")),
            C.box("CrossH", (0.1, 0.02, 0.03), (-0.2, -0.175, 0.44), C.mat("agate")),
        ]
    if o.get("wrench"):
        tparts += [
            C.box("WrenchShaft", (0.04, 0.03, 0.34), (0.12, 0.27, 0.62), C.mat("metal", metallic=0.7), rot=(0, R(25), 0)),
            C.torus("WrenchHead", 0.05, 0.018, (0.19, 0.27, 0.78), C.mat("metal", metallic=0.7), rot=(R(90), 0, 0)),
        ]
    if o.get("fan"):
        tparts += [
            C.cyl("FanHub", 0.04, 0.05, (0, 0.28, 0.72), C.mat("brass", metallic=0.8), rot=(R(90), 0, 0), verts=10),
            C.box("Blade1", (0.04, 0.02, 0.3), (0, 0.29, 0.72), C.mat("white"), rot=(0, R(30), 0)),
            C.box("Blade2", (0.04, 0.02, 0.3), (0, 0.29, 0.72), C.mat("white"), rot=(0, R(-30), 0)),
        ]
    if o.get("cape"):
        tparts.append(C.box("Cape", (0.44, 0.05, 0.5), (0, 0.18, 0.5), C.mat(o["cape"]), bevel=0.02,
                            rot=(R(-8), 0, 0)))
    if o.get("pads"):
        for x in (-0.24, 0.24):
            tparts.append(C.sphere(f"Pad{x}", 0.1, (x, 0, 0.73), C.mat("brass", rough=0.35, metallic=0.7),
                                   scale=(1.1, 1.1, 0.6)))
    for p in tparts:
        C.parent(p, torso)

    head = C.empty("Head", (0, 0, 0.74))
    C.parent(head, torso)
    style = o.get("style", "beanie")
    brass = C.mat("brass", rough=0.3, metallic=0.8)
    hparts = [
        C.sphere("Skull", 0.19, (0, 0, 0.92), C.mat("skin"), scale=(1, 0.95, 0.95)),
        C.sphere("EyeL", 0.022, (-0.065, -0.175, 0.925), C.mat("tile_light", emission=4) if o.get("glow") else C.mat("black")),
        C.sphere("EyeR", 0.022, (0.065, -0.175, 0.925), C.mat("tile_light", emission=4) if o.get("glow") else C.mat("black")),
    ]
    if o.get("mask", True):
        hparts += [
            C.cyl("Scarf", 0.17, 0.12, (0, -0.01, 0.83), C.mat(o["scarf"]), verts=18),
            C.box("Mask", (0.2, 0.06, 0.1), (0, -0.17, 0.85), C.mat(o["scarf"]), bevel=0.03),
        ]
    else:
        hparts += [
            C.cyl("Collar", 0.16, 0.06, (0, 0, 0.78), C.mat(o["scarf"]), verts=18),
            C.box("Mouth", (0.06, 0.01, 0.015), (0, -0.18, 0.86), C.mat("skin_dark")),
        ]
    if o.get("mustache"):
        hparts.append(C.box("Mustache", (0.13, 0.03, 0.035), (0, -0.18, 0.875), C.mat(o["mustache"]), bevel=0.012))
    if o.get("beard"):
        hparts.append(C.sphere("Beard", 0.13, (0, -0.1, 0.83), C.mat(o["beard"]), scale=(1.05, 0.7, 0.85)))
    if o.get("hair"):
        hparts.append(C.sphere("Hair", 0.195, (0, 0.02, 0.96), C.mat(o["hair"]), scale=(1.03, 1.0, 0.75)))
        if o.get("long"):
            hparts.append(C.box("HairBack", (0.3, 0.1, 0.3), (0, 0.15, 0.8), C.mat(o["hair"]), bevel=0.05))
    hat = C.mat(o["hat"])
    if style == "beanie":
        hparts += [
            C.sphere("Hat", 0.2, (0, 0.01, 0.99), hat, scale=(1.02, 1.02, 0.62)),
            C.box("HatBrim", (0.36, 0.08, 0.03), (0, -0.15, 0.97), hat, bevel=0.01),
        ]
    elif style == "cap":
        hparts += [
            C.sphere("Hat", 0.2, (0, 0.01, 1.0), hat, scale=(1.02, 1.02, 0.5)),
            C.box("HatBrim", (0.3, 0.16, 0.025), (0, -0.2, 0.98), hat, bevel=0.01),
            C.box("HatBadge", (0.06, 0.02, 0.05), (0, -0.19, 1.04), brass),
        ]
    elif style == "helmet":
        hparts += [
            C.sphere("Helmet", 0.23, (0, 0.06, 0.98), hat, scale=(1, 1, 0.92)),
            C.box("Visor", (0.3, 0.06, 0.07), (0, -0.15, 1.08), C.mat("shadow", rough=0.2), bevel=0.02,
                  rot=(R(-25), 0, 0)),
        ]
    elif style == "firehelmet":
        hparts += [
            C.sphere("Helmet", 0.21, (0, 0.0, 1.0), hat, scale=(1, 1.05, 0.7)),
            C.cyl("HelmetBrim", 0.27, 0.025, (0, 0.03, 0.95), hat, verts=24),
            C.box("HelmetRidge", (0.04, 0.36, 0.06), (0, 0.0, 1.13), C.mat("rust"), bevel=0.01),
        ]
    elif style == "hood":
        hparts += [
            C.sphere("Hood", 0.24, (0, 0.08, 0.96), hat, scale=(1, 1.0, 1.05)),
            C.box("HoodFace", (0.24, 0.02, 0.2), (0, -0.155, 0.92), C.mat("shadow"), bevel=0.04),
        ]
    elif style == "headscarf":
        hparts += [
            C.sphere("Scarf2", 0.215, (0, 0.07, 0.96), hat, scale=(1, 0.95, 1.0)),
            C.cyl("ScarfChin", 0.17, 0.08, (0, 0.0, 0.8), hat, verts=18),
            C.box("ScarfTail", (0.14, 0.06, 0.2), (0.08, 0.16, 0.78), hat, bevel=0.03, rot=(R(15), 0, 0)),
        ]
    elif style == "wide":
        hparts += [
            C.cyl("HatBrim", 0.34, 0.03, (0, 0, 1.02), hat, verts=24),
            C.cyl("HatTop", 0.17, 0.16, (0, 0, 1.1), hat, verts=18),
            C.torus("HatBand", 0.172, 0.018, (0, 0, 1.05), C.mat(o["scarf"])),
        ]
    elif style == "crest":
        hparts += [
            C.sphere("Helmet", 0.215, (0, 0.0, 0.99), hat, scale=(1, 1, 0.8)),
            C.box("Crest", (0.05, 0.32, 0.16), (0, 0.02, 1.17), C.mat("agate"), bevel=0.02),
            C.box("NoseGuard", (0.04, 0.03, 0.12), (0, -0.2, 0.92), hat, bevel=0.01),
        ]
    if o.get("goggles", True) and style not in ("helmet", "hood"):
        z = 1.03 if style in ("beanie", "none", "headscarf") else 1.0
        hparts += [
            C.torus("GoggleL", 0.045, 0.014, (-0.07, -0.165, z), brass, rot=(R(90), 0, 0)),
            C.torus("GoggleR", 0.045, 0.014, (0.07, -0.165, z), brass, rot=(R(90), 0, 0)),
        ]
    for p in hparts:
        C.parent(p, head)

    def arm(side, x):
        pivot = C.empty(f"Arm{side}", (x, 0, 0.7))
        C.parent(pivot, torso)
        parts = [
            C.box(f"Sleeve{side}", (0.11, 0.12, 0.3), (x, 0, 0.56), C.mat(o["jacket"]), bevel=0.03),
            C.sphere(f"Hand{side}", 0.065, (x, 0, 0.39), C.mat("skin")),
        ]
        for p in parts:
            C.parent(p, pivot)
        return pivot

    arm_l = arm("L", -0.27)
    arm_r = arm("R", 0.27)
    if o.get("shield"):
        sh = [
            C.cyl("Shield", 0.17, 0.04, (-0.36, 0, 0.55), C.mat("metal", rough=0.4, metallic=0.6),
                  rot=(0, R(90), 0), verts=20),
            C.cyl("ShieldBoss", 0.06, 0.05, (-0.38, 0, 0.55), C.mat("brass", metallic=0.8), rot=(0, R(90), 0), verts=12),
            C.torus("ShieldRim", 0.17, 0.015, (-0.36, 0, 0.55), C.mat(o["scarf"]), rot=(0, R(90), 0)),
        ]
        for p in sh:
            C.parent(p, arm_l)

    # Tüfek kendi pivotunda: duruşa göre çaprazdan nişan pozisyonuna geçer.
    # Tüfek pivotu dünya merkezinde kurulur; duruşlar konumunu torsoya göre ayarlar.
    gun = C.empty("Gun", (0, 0, 0))
    C.parent(gun, torso)
    gparts = [
        C.box("Receiver", (0.1, 0.46, 0.13), (0, -0.1, 0), C.mat("metal_dark", rough=0.5, metallic=0.5),
              bevel=0.015),
        C.cyl("Barrel", 0.032, 0.36, (0, -0.5, 0.025), C.mat("metal", rough=0.4, metallic=0.7),
              rot=(R(90), 0, 0), verts=10),
        C.box("Stock", (0.09, 0.26, 0.15), (0, 0.24, -0.03), C.mat("wood"), bevel=0.02),
        C.box("Grip", (0.08, 0.14, 0.05), (0, -0.3, -0.06), C.mat("wood"), bevel=0.015),
        C.box("Mag", (0.07, 0.09, 0.16), (0, -0.12, -0.12), C.mat("metal_dark"), bevel=0.01),
    ]
    if o.get("scope"):
        gparts += [
            C.cyl("Scope", 0.035, 0.22, (0, -0.14, 0.1), C.mat("black", rough=0.3), rot=(R(90), 0, 0), verts=10),
            C.cyl("ScopeLens", 0.03, 0.01, (0, -0.255, 0.1), C.mat("glass", rough=0.05), rot=(R(90), 0, 0), verts=10),
        ]
    for p in gparts:
        C.parent(p, gun)
    flash = C.sphere("Flash", 0.12, (0, -0.8, 0.025), C.mat("fire", emission=6.0), scale=(0.8, 1.6, 0.8),
                     segments=10)
    C.parent(flash, gun)

    return dict(root=root, hips=hips, torso=torso, head=head, leg_l=leg_l, leg_r=leg_r,
                arm_l=arm_l, arm_r=arm_r, gun=gun, flash=flash)


def pose(rig, *, hips_z=0.0, lean=0.0, leg=0.0, arm=0.0, aim=False, recoil=0.0, flash=False, head=0.0):
    """Tek bir kareyi kurar. Açılar derece."""
    rig["hips"].location.z = 0.36 + hips_z
    rig["torso"].rotation_euler = (R(lean), 0, 0)
    rig["head"].rotation_euler = (R(head), 0, 0)
    rig["leg_l"].rotation_euler = (R(leg), 0, 0)
    rig["leg_r"].rotation_euler = (R(-leg), 0, 0)
    if aim:
        # Kollar öne, tüfek omuz hizasında ileriye.
        rig["arm_l"].rotation_euler = (R(-80 + recoil * 12), 0, R(38))
        rig["arm_r"].rotation_euler = (R(-62 + recoil * 12), 0, R(-18))
        rig["gun"].rotation_euler = (R(recoil * 10), 0, 0)
        rig["gun"].location = (0.1, -0.22 + recoil * 0.06, 0.62)
    else:
        rig["arm_l"].rotation_euler = (R(-arm - 35), 0, R(-20))
        rig["arm_r"].rotation_euler = (R(arm - 30), 0, R(15))
        rig["gun"].rotation_euler = (R(50), R(0), R(-60))
        rig["gun"].location = (0.0, -0.2, 0.55)
    rig["flash"].hide_render = not flash


ANIMS = {
    # ad: kare listesi (pose argümanları)
    "idle": [dict(hips_z=0.012 * math.sin(i / 6 * 2 * math.pi), head=2 * math.sin(i / 6 * 2 * math.pi))
             for i in range(6)],
    "walk": [dict(hips_z=0.025 * abs(math.sin(i / 8 * 2 * math.pi)),
                  leg=32 * math.sin(i / 8 * 2 * math.pi),
                  arm=28 * math.sin(i / 8 * 2 * math.pi),
                  lean=-4) for i in range(8)],
    "shoot": [dict(aim=True, recoil=r, flash=f, lean=-6 + r * 4)
              for r, f in [(0, False), (1, True), (0.7, True), (0.4, False), (0.15, False), (0, False)]],
    "hurt": [dict(lean=l, head=h) for l, h in [(0, 0), (14, 12), (10, 8), (4, 3)]],
    "death": [dict(lean=l, hips_z=z) for l, z in [(10, 0), (30, -0.05), (60, -0.12), (80, -0.18), (88, -0.2)]],
}

# Yön: karakter modeli -Y'ye bakar. ur: ekranda yukarı-sağ (+Y), dl: aşağı-sol (-Y).
DIRS = {"ur": 180, "dl": 0}


def portrait(outfit):
    """Kahraman kartı için bel üstü portre: alçak açı, hafif yandan."""
    from mathutils import Vector

    scene = C.reset()
    rig = build(outfit)
    pose(rig, arm=0)
    # Portrede tüfek yok: yüzü kapatmasın.
    for ch in rig["gun"].children_recursive:
        ch.hide_render = True
    rig["arm_l"].rotation_euler = (R(-10), 0, R(-8))
    rig["arm_r"].rotation_euler = (R(-10), 0, R(8))
    rig["root"].rotation_euler = (0, 0, R(-20))
    C.outline(scene, thickness=2.2)
    C.sun(angle_deg=(55, 0, 20), strength=3.6)
    cam_data = bpy.data.cameras.new("Cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = 1.0
    cam = bpy.data.objects.new("Cam", cam_data)
    bpy.context.collection.objects.link(cam)
    target = Vector((0, 0, 0.8))
    elev, azim, d = R(12), R(25), 20
    cam.location = target + Vector((d * math.cos(elev) * math.sin(azim), -d * math.cos(elev) * math.cos(azim),
                                     d * math.sin(elev)))
    cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam
    scene.render.resolution_x = scene.render.resolution_y = 512
    bpy.context.view_layer.update()
    C.render(os.path.join(C.OUT, "portraits", f"{outfit}.png"))


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if argv and argv[0] == "portrait":
        for o in argv[1:] or list(OUTFITS):
            portrait(o)
        return
    outfit = argv[0] if argv else "hanci"
    only = argv[1] if len(argv) > 1 else None
    scene = C.reset()
    rig = build(outfit)
    C.outline(scene, thickness=1.2)
    C.sun()
    C.iso_camera(scene, ortho_scale=1.9, target=(0, 0, 0.55), res=(256, 256))
    out = os.path.join(C.OUT, outfit)
    for d, rot in DIRS.items():
        rig["root"].rotation_euler = (0, 0, R(rot))
        for name, frames in ANIMS.items():
            if only and name != only:
                continue
            for i, kw in enumerate(frames):
                pose(rig, **kw)
                bpy.context.view_layer.update()
                C.render(os.path.join(out, f"{name}_{d}_{i}.png"))


main()
