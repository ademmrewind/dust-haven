"""Dust Haven ortak Blender stili: izometrik kamera, ışık, palet, dış çizgi.

Bütün model betikleri bunu kullanır; böylece her görsel aynı açıdan, aynı
ışıkla ve aynı renklerle çıkar (GDD §11.1 "Pas ve Çini").
"""
import math
import os

import bpy
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(HERE, "..", "renders"))

# Palet (sRGB hex). Malzemeler doğrusal renge çevrilerek kurulur.
PALETTE = {
    "dust": "#C4633A",
    "rust": "#8A3B22",
    "sand": "#E8D3A8",
    "sand_dark": "#C9AE7E",
    "stone": "#D8C29A",
    "stone_dark": "#A88B62",
    "shadow": "#3E2A35",
    "tile": "#1F9AA0",
    "tile_light": "#5CC3C2",
    "agate": "#B5172E",
    "brass": "#C9A043",
    "copper": "#B8683A",
    "ink": "#2A1D17",
    "wood": "#8A5A34",
    "wood_dark": "#5E3B22",
    "metal": "#7D7468",
    "metal_dark": "#4F4842",
    "water": "#3FA7D6",
    "cloth": "#6E7B4F",
    "cloth_dark": "#4E5836",
    "skin": "#D9A27A",
    "skin_dark": "#B07A55",
    "white": "#F5EEDC",
    "black": "#1E1A18",
    "fire": "#FFC23D",
    "leaf": "#6FA34A",
    "leaf_dark": "#4C7A34",
    "soil": "#6B4A2E",
    "glass": "#9FD3D6",
}


def srgb_to_linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def rgba(hex_color, alpha=1.0):
    h = hex_color.lstrip("#")
    r, g, b = (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return (srgb_to_linear(r), srgb_to_linear(g), srgb_to_linear(b), alpha)


_mats = {}


def mat(name, rough=0.85, metallic=0.0, emission=0.0):
    """Paletten (önbellekli) malzeme."""
    key = (name, rough, metallic, emission)
    if key in _mats:
        return _mats[key]
    m = bpy.data.materials.new(f"{name}_{len(_mats)}")
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    col = rgba(PALETTE[name])
    bsdf.inputs["Base Color"].default_value = col
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metallic
    if emission > 0:
        bsdf.inputs["Emission Color"].default_value = col
        bsdf.inputs["Emission Strength"].default_value = emission
    m.diffuse_color = col
    _mats[key] = m
    return m


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _mats.clear()
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    try:
        scene.eevee.taa_render_samples = 32
    except AttributeError:
        pass
    # Dünya: sıcak, yumuşak ortam ışığı.
    world = bpy.data.worlds.new("World")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    bg.inputs["Color"].default_value = rgba("#F2D9B0")
    bg.inputs["Strength"].default_value = 0.9
    return scene


def outline(scene, thickness=1.6):
    """Freestyle ile ince koyu kahve dış çizgi."""
    scene.render.use_freestyle = True
    scene.render.line_thickness_mode = "ABSOLUTE"
    scene.render.line_thickness = thickness
    vl = scene.view_layers[0]
    vl.use_freestyle = True
    fs = vl.freestyle_settings
    ls = fs.linesets[0] if fs.linesets else fs.linesets.new("LineSet")
    ls.select_by_visibility = True
    ls.select_by_edge_types = True
    ls.select_silhouette = True
    ls.select_border = True
    ls.select_crease = True
    ls.select_external_contour = True
    if ls.linestyle is None:
        ls.linestyle = bpy.data.linestyles.new("Ink")
    ls.linestyle.color = rgba(PALETTE["ink"])[:3]
    ls.linestyle.thickness = thickness
    fs.crease_angle = math.radians(140)


def sun(angle_deg=(52, 0, 35), strength=3.2, color="#FFE2B8"):
    data = bpy.data.lights.new("Sun", "SUN")
    data.energy = strength
    data.color = rgba(color)[:3]
    data.angle = math.radians(8)
    obj = bpy.data.objects.new("Sun", data)
    obj.rotation_euler = tuple(math.radians(a) for a in angle_deg)
    bpy.context.collection.objects.link(obj)
    # Gölgeleri yumuşatan ikinci, soğuk dolgu ışığı.
    fill = bpy.data.lights.new("Fill", "SUN")
    fill.energy = 0.8
    fill.color = rgba("#B9C7E8")[:3]
    fobj = bpy.data.objects.new("Fill", fill)
    fobj.rotation_euler = (math.radians(60), 0, math.radians(215))
    bpy.context.collection.objects.link(fobj)
    return obj


def iso_camera(scene, ortho_scale=6.0, target=(0, 0, 0.6), res=(1024, 1024)):
    """Oyunun sabit kamera açısı: 30° tepe açısı, 45° dönük, ortografik."""
    cam_data = bpy.data.cameras.new("Cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = ortho_scale
    cam = bpy.data.objects.new("Cam", cam_data)
    bpy.context.collection.objects.link(cam)
    t = Vector(target)
    elev = math.radians(30)
    azim = math.radians(45)
    d = 30
    cam.location = t + Vector((
        d * math.cos(elev) * math.sin(azim),
        -d * math.cos(elev) * math.cos(azim),
        d * math.sin(elev),
    ))
    direction = t - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam
    scene.render.resolution_x, scene.render.resolution_y = res
    return cam


# ------------------------------------------------------------ ilkel şekiller

def _finish(obj, material, bevel=0.0, smooth=False):
    if material is not None:
        obj.data.materials.append(material)
    if bevel > 0:
        mod = obj.modifiers.new("Bevel", "BEVEL")
        mod.width = bevel
        mod.segments = 2
        mod.limit_method = "ANGLE"
    if smooth:
        for p in obj.data.polygons:
            p.use_smooth = True
    return obj


def box(name, size, loc, material, bevel=0.02, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot)
    o = bpy.context.active_object
    o.name = name
    o.scale = size
    bpy.ops.object.transform_apply(scale=True)
    return _finish(o, material, bevel)


def cyl(name, radius, depth, loc, material, verts=16, rot=(0, 0, 0), bevel=0.01):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=radius, depth=depth, location=loc, rotation=rot)
    o = bpy.context.active_object
    o.name = name
    return _finish(o, material, bevel, smooth=True)


def sphere(name, radius, loc, material, scale=(1, 1, 1), segments=16):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=segments // 2, radius=radius, location=loc)
    o = bpy.context.active_object
    o.name = name
    o.scale = scale
    bpy.ops.object.transform_apply(scale=True)
    return _finish(o, material, 0, smooth=True)


def torus(name, major, minor, loc, material, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor, location=loc, rotation=rot,
                                     major_segments=24, minor_segments=8)
    o = bpy.context.active_object
    o.name = name
    return _finish(o, material, 0, smooth=True)


def parent(child, par):
    child.parent = par
    child.matrix_parent_inverse = par.matrix_world.inverted()


def empty(name, loc=(0, 0, 0)):
    e = bpy.data.objects.new(name, None)
    e.location = loc
    bpy.context.collection.objects.link(e)
    return e


def render(path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    print("RENDERED", path)
