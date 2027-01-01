"""Street still for script 004. Run:
blender -b --factory-startup -P src/blender/still.py -- OUT.png [scale] [frames]
"""
import math
import random
import sys
import time

import bmesh
import bpy
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:]
OUT = args[0]
SCALE = int(args[1]) if len(args) > 1 else 100
FRAMES = int(args[2]) if len(args) > 2 else 1
random.seed(4)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
COL = scene.collection


def lin(hexstr):
    def f(c):
        c /= 255
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return tuple(f(int(hexstr[i:i + 2], 16)) for i in (0, 2, 4)) + (1,)


MATS = {}


def mat(color, rough=0.7, noise=0.0, scale=6.0, bump=0.0, metal=0.0, glow=0.0):
    key = (color, rough, noise, scale, bump, metal, glow)
    if key in MATS:
        return MATS[key]
    m = bpy.data.materials.new(color)
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = lin(color)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if glow:
        b.inputs["Emission Color"].default_value = lin(color)
        b.inputs["Emission Strength"].default_value = glow
    if noise or bump:
        tc = nt.nodes.new("ShaderNodeTexCoord")
        tx = nt.nodes.new("ShaderNodeTexNoise")
        tx.inputs["Scale"].default_value = scale
        tx.inputs["Detail"].default_value = 6
        nt.links.new(tc.outputs["Object"], tx.inputs["Vector"])
        if noise:
            ramp = nt.nodes.new("ShaderNodeValToRGB")
            c = lin(color)
            ramp.color_ramp.elements[0].position = 0.3
            ramp.color_ramp.elements[0].color = tuple(v * (1 - noise) for v in c[:3]) + (1,)
            ramp.color_ramp.elements[1].position = 0.7
            ramp.color_ramp.elements[1].color = tuple(min(1, v * (1 + noise * 0.5)) for v in c[:3]) + (1,)
            nt.links.new(tx.outputs["Fac"], ramp.inputs["Fac"])
            nt.links.new(ramp.outputs["Color"], b.inputs["Base Color"])
        if bump:
            bp = nt.nodes.new("ShaderNodeBump")
            bp.inputs["Strength"].default_value = bump
            bp.inputs["Distance"].default_value = 0.05
            nt.links.new(tx.outputs["Fac"], bp.inputs["Height"])
            nt.links.new(bp.outputs["Normal"], b.inputs["Normal"])
    MATS[key] = m
    return m


def obj(mesh, material, loc=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1), parent=None):
    o = bpy.data.objects.new("o", mesh)
    if material and not mesh.materials:
        mesh.materials.append(material)
    elif material:
        o_slot = True
    o.location, o.rotation_euler, o.scale = loc, rot, scale
    o.parent = parent
    COL.objects.link(o)
    if material:
        o.material_slots[0].link = "OBJECT"
        o.material_slots[0].material = material
    return o


CACHE = {}


def bm_mesh(key, build, smooth=True):
    if key not in CACHE:
        bm = bmesh.new()
        build(bm)
        me = bpy.data.meshes.new(str(key))
        bm.to_mesh(me)
        bm.free()
        me.materials.append(None)
        if smooth:
            me.shade_auto_smooth() if hasattr(me, "shade_auto_smooth") else me.shade_smooth()
        CACHE[key] = me
    return CACHE[key]


def box(size, loc, material, bevel=0.02, rot=(0, 0, 0), parent=None, taper=1.0):
    size = tuple(round(s, 3) for s in size)
    bevel = min(bevel, min(size) * 0.45)

    def build(bm):
        bmesh.ops.create_cube(bm, size=1)
        for v in bm.verts:
            k = taper if v.co.z > 0 else 1.0
            v.co.x *= size[0] * k
            v.co.y *= size[1] * k
            v.co.z *= size[2]
        if bevel > 0:
            r = bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bevel, segments=3, profile=0.5, affect="EDGES")
            for f in r["faces"]:
                f.smooth = True
        for f in bm.faces:
            f.smooth = True
    return obj(bm_mesh(("box", size, round(bevel, 3), taper), build), material, loc, rot, parent=parent)


def cyl(r1, r2, h, loc, material, seg=16, rot=(0, 0, 0), parent=None):
    def build(bm):
        bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r1, radius2=r2, depth=h)
    return obj(bm_mesh(("cyl", r1, r2, h, seg), build), material, loc, rot, parent=parent)


def ball(r, loc, material, scale=(1, 1, 1), parent=None, rot=(0, 0, 0), sub=3):
    def build(bm):
        bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1)
        for f in bm.faces:
            f.smooth = True
    return obj(bm_mesh(("ball", sub), build), material, loc, rot, tuple(r * s for s in scale), parent)


def tube(points, radius, material, parent=None, taper=False):
    cu = bpy.data.curves.new("t", "CURVE")
    cu.dimensions = "3D"
    cu.bevel_depth = radius
    cu.bevel_resolution = 2
    cu.use_fill_caps = True
    sp = cu.splines.new("BEZIER")
    sp.bezier_points.add(len(points) - 1)
    for i, (p, co) in enumerate(zip(sp.bezier_points, points)):
        p.co = co
        p.handle_left_type = p.handle_right_type = "AUTO"
        if taper:
            p.radius = 1 - 0.9 * i / (len(points) - 1)
    cu.materials.append(material)
    o = bpy.data.objects.new("t", cu)
    o.parent = parent
    COL.objects.link(o)
    return o


def empty(loc, rot_z=0.0, scale=1.0, parent=None):
    e = bpy.data.objects.new("e", None)
    e.location, e.rotation_euler, e.scale = loc, (0, 0, rot_z), (scale,) * 3
    e.parent = parent
    COL.objects.link(e)
    return e


# ---------------------------------------------------------------- street
def ground():
    box((40, 80, 0.2), (0, 25, -0.16), mat("9c8566", 0.95), 0)
    stones = ["e8d3ab", "dcc296", "efdfbd", "d3b688", "e2c9a0"]
    # fan-pattern cobbles
    for cx_i in range(-3, 4):
        for cy_i in range(-6, 22):
            cx, cy = cx_i * 2.0 + (cy_i % 2), cy_i * 1.0
            for ring in range(1, 7):
                r = ring * 0.19
                n = max(3, int(math.pi * r / 0.17))
                for k in range(n):
                    a = math.pi * (k + 0.5) / n
                    x, y = cx + r * math.cos(a), cy + r * math.sin(a)
                    if abs(x) > 5.2 or y < -5 or y > 20 or (ring > 5 and abs(a - math.pi / 2) < 0.9):
                        continue
                    box((0.165, 0.17, 0.08), (x, y, -0.04 + random.uniform(-0.006, 0.006)),
                        mat(random.choice(stones), 0.8, 0.12, 9, 0.3), 0.025, (0, 0, a + math.pi / 2))


def leaves(center, n, spread, colors, size=0.09, parent=None):
    for _ in range(n):
        while True:
            d = Vector([random.uniform(-1, 1) for _ in range(3)])
            if d.length <= 1:
                break
        p = Vector(center) + Vector((d.x * spread[0], d.y * spread[1], d.z * spread[2]))
        ball(size * random.uniform(0.7, 1.25), p, mat(random.choice(colors), 0.55), (1, 0.8, 0.25),
             parent, (random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(0, 6)), 1)


def window(f, x, z, shutter, w=0.75, h=1.15, flowers=False, balcony=False):
    """f = facade empty; local +x runs along the wall, -y points out of it."""
    stone = mat("f1e4c6", 0.8, 0.08, 8, 0.2)
    wood = mat(shutter, 0.6, 0.12, 14, 0.25)
    box((w + 0.22, 0.1, h + 0.22), (x, -0.03, z), stone, 0.025, parent=f)
    box((w, 0.06, h), (x, -0.07, z), mat("24384f", 0.08, metal=0.4), 0, parent=f)
    for dx, dz, sx, sz in ((0, 0, 0.05, h), (0, h * 0.17, w, 0.045), (0, -h * 0.17, w, 0.045)):
        box((sx, 0.04, sz), (x + dx, -0.11, z + dz), stone, 0.01, parent=f)
    box((w + 0.34, 0.24, 0.09), (x, -0.12, z - h / 2 - 0.12), stone, 0.025, parent=f)
    for side in (-1, 1):
        sx = x + side * (w / 2 + 0.33)
        box((0.4, 0.08, h + 0.06), (sx, -0.1, z), wood, 0.015, parent=f)
        for i in range(9):
            box((0.3, 0.05, 0.055), (sx, -0.15, z - h / 2 + 0.12 + i * (h - 0.2) / 8), wood, 0.012, (0.5, 0, 0), f)
    if flowers or balcony:
        zb = z - h / 2 - 0.22
        box((w + 0.15, 0.24, 0.2), (x, -0.26, zb), mat("b5603a", 0.9, 0.15, 10, 0.2), 0.03, parent=f, taper=1.12)
        leaves((x, -0.29, zb + 0.16), 90, (w * 0.62, 0.15, 0.13), ["3f8a2e", "57a338", "2f7027"], 0.075, f)
        leaves((x, -0.33, zb + 0.22), 40, (w * 0.62, 0.14, 0.12),
               random.choice([["e83e8c", "ff6fae"], ["e5352b", "ff6a4d"], ["9b4dca", "c77dff"]]), 0.055, f)
    if balcony:
        zb = z - h / 2 - 0.36
        iron = mat("1d1d22", 0.35, metal=0.8)
        box((w + 1.25, 0.65, 0.12), (x, -0.34, zb), stone, 0.03, parent=f)
        box((w + 1.2, 0.05, 0.05), (x, -0.64, zb + 0.62), iron, 0.012, parent=f)
        n = 13
        for i in range(n):
            cyl(0.018, 0.018, 0.6, (x - (w + 1.2) / 2 + i * (w + 1.2) / (n - 1), -0.64, zb + 0.34), iron, 8, parent=f)


def roof(f, width, z):
    terra = ["c4502c", "b4431f", "d2603a", "a93d22"]
    for i in range(int(width / 0.2) + 1):
        x = -width / 2 + i * 0.2
        for row in range(3):
            cyl(0.095, 0.115, 0.36, (x, -0.3 + row * 0.26, z + row * 0.13), mat(random.choice(terra), 0.75, 0.2, 7, 0.3),
                10, (math.radians(-63), 0, 0), f)
    box((width + 0.1, 0.2, 0.14), (0, -0.08, z - 0.15), mat("f1e4c6", 0.8), 0.03, parent=f)


def door(f, x, color):
    stone = mat("f1e4c6", 0.8, 0.08, 8, 0.2)
    wood = mat(color, 0.55, 0.18, 12, 0.3)
    cyl(0.72, 0.72, 0.12, (x, -0.02, 1.95), stone, 32, (math.pi / 2, 0, 0), f)
    box((1.44, 0.12, 1.95), (x, -0.02, 0.975), stone, 0.02, parent=f)
    cyl(0.54, 0.54, 0.12, (x, -0.07, 1.95), wood, 32, (math.pi / 2, 0, 0), f)
    box((1.08, 0.12, 1.95), (x, -0.07, 0.975), wood, 0.01, parent=f)
    for i in range(-2, 3):
        box((0.025, 0.02, 2.3), (x + i * 0.2, -0.135, 1.15), mat("2a1c14", 0.8), 0.005, parent=f)
    ball(0.055, (x + 0.34, -0.17, 1.05), mat("d9a441", 0.25, metal=1), parent=f)


def building(y, side, wall, shutter, height, width):
    # facade faces the street (towards x=0)
    f = empty((side * 4.6, y, 0), -side * math.pi / 2)
    plaster = mat(wall, 0.92, 0.14, 1.6, 0.35)
    box((width, 2.0, height), (0, 1.0, height / 2), plaster, 0.04, parent=f)
    box((width + 0.04, 0.1, 0.55), (0, -0.02, 0.27), mat("cdb690", 0.9, 0.2, 5, 0.4), 0.02, parent=f)
    box((width + 0.08, 0.16, 0.13), (0, -0.04, 2.9), mat("f1e4c6", 0.8), 0.03, parent=f)
    door(f, -width / 4, random.choice(["2f6f8f", "7a4a2b", "3f7d55"]))
    window(f, width / 4, 1.55, shutter, flowers=True)
    z = 3.9
    while z < height - 0.6:
        for i, x in enumerate((-width / 4, width / 4)):
            window(f, x, z, shutter, flowers=random.random() < 0.5, balcony=(i == 1 and z < 4.5))
        z += 2.0
    for _ in range(14):  # broken plaster patches showing brick
        x, zz = random.uniform(-width / 2 + 0.2, width / 2 - 0.2), random.uniform(0.7, 1.3)
        box((0.22, 0.03, 0.09), (x, -0.005, zz), mat(random.choice(["c98a5e", "b9744c"]), 0.9), 0.012, parent=f)
    roof(f, width, height + 0.1)


def lamp(x, y):
    iron = mat("17191f", 0.35, metal=0.8)
    cyl(0.14, 0.09, 0.35, (x, y, 0.17), iron)
    cyl(0.055, 0.045, 2.9, (x, y, 1.7), iron)
    for dx in (-0.32, 0, 0.32):
        z = 3.4 if dx == 0 else 3.05
        if dx:
            tube([(x, y, 2.75), (x + dx * 0.7, y, 2.8), (x + dx, y, z - 0.2)], 0.022, iron)
        cyl(0.09, 0.14, 0.28, (x + dx, y, z), mat("ffe3a1", 0.2, glow=0.6), 6)
        cyl(0.18, 0.02, 0.14, (x + dx, y, z + 0.2), iron, 6)
        cyl(0.04, 0.1, 0.1, (x + dx, y, z - 0.18), iron, 6)


def tree(x, y):
    cyl(0.26, 0.36, 0.55, (x, y, 0.28), mat("b5603a", 0.9, 0.15, 10, 0.2), 20)
    cyl(0.38, 0.38, 0.08, (x, y, 0.56), mat("c8754d", 0.85), 20)
    tube([(x, y, 0.5), (x + 0.06, y, 1.1), (x, y, 1.75)], 0.07, mat("6b4329", 0.9, 0.2, 12, 0.4))
    leaves((x, y, 2.15), 650, (0.68, 0.68, 0.6), ["3f8a2e", "57a338", "2f7027", "6db944"], 0.11)
    for _ in range(11):
        a, b = random.uniform(0, 6.28), random.uniform(-0.7, 0.8)
        ball(0.075, (x + 0.6 * math.cos(a) * math.cos(b), y + 0.6 * math.sin(a) * math.cos(b), 2.15 + 0.52 * math.sin(b)),
             mat("ff9a1f", 0.45, 0.1, 20, 0.2))


def bunting(y, z):
    cols = ["e5352b", "fdf6e3", "2f6fd6", "f5b82e", "3f9d55"]
    pts = [(-4.6 + 9.2 * i / 24, y + random.uniform(-0.03, 0.03), z - 0.55 * math.sin(math.pi * i / 24)) for i in range(25)]
    tube(pts, 0.008, mat("3a2b20", 0.9))

    def tri(bm):
        v = [bm.verts.new(p) for p in ((-0.14, 0, 0), (0.14, 0, 0), (0, 0, -0.34))]
        bm.faces.new(v)
    me = bm_mesh("flag", tri, smooth=False)
    for i in range(1, 24):
        obj(me, mat(cols[i % len(cols)], 0.7), pts[i], (random.uniform(-0.25, 0.25), 0, random.uniform(-0.3, 0.3)))


def tower(x, y):
    stone = mat("e3b878", 0.85, 0.15, 1.5, 0.3)
    trim = mat("f4e6c5", 0.8)
    box((3.2, 3.2, 11), (x, y, 5.5), stone, 0.08)
    for z in (5.5, 8.5, 11):
        box((3.5, 3.5, 0.28), (x, y, z), trim, 0.05)
    for dx in (-0.75, 0.75):
        box((0.8, 0.1, 1.2), (x + dx, y - 1.62, 9.4), mat("3a2b3a", 0.6), 0.02)
        cyl(0.4, 0.4, 0.1, (x + dx, y - 1.62, 10.0), mat("3a2b3a", 0.6), 24, (math.pi / 2, 0, 0))
    cyl(0.7, 0.7, 0.1, (x, y - 1.65, 7.2), trim, 32, (math.pi / 2, 0, 0))
    cyl(0.55, 0.55, 0.1, (x, y - 1.7, 7.2), mat("2f5fa8", 0.4), 32, (math.pi / 2, 0, 0))
    box((2.4, 2.4, 1.6), (x, y, 11.8), stone, 0.06)
    ball(1.45, (x, y, 12.6), mat("c4502c", 0.6, 0.2, 5, 0.3), (1, 1, 1.15))
    cyl(0.06, 0.02, 1.2, (x, y, 14.6), mat("d9a441", 0.25, metal=1))


def street():
    ground()
    walls = ["e9a15f", "d9705a", "f2d28a", "8fb8c9", "e7b7a0", "efc27a"]
    shutters = ["2f6f8f", "3f7d55", "8c3b2e", "2d5f9e"]
    for side in (-1, 1):
        y = -1.5
        i = 0 if side < 0 else 3
        while y < 19:
            w = random.uniform(3.0, 3.8)
            building(y + w / 2, side, walls[i % 6], shutters[(i + 1) % 4], random.uniform(5.6, 7.6), w)
            y += w
            i += 1
    # far end of the street
    for x, w, c, h in ((-4.6, 4.2, "f2d28a", 6), (4.6, 4.2, "d9705a", 5.4), (0.2, 4.6, "e7b7a0", 4.4)):
        f = empty((x, 22.5, 0))
        box((w, 2, h), (0, 1, h / 2), mat(c, 0.9, 0.12, 1.5, 0.3), 0.05, parent=f)
        for dx in (-w / 4, w / 4):
            window(f, dx, 2.2, "2d5f9e", flowers=True)
        roof(f, w, h + 0.1)
    tower(0.6, 30)
    for y, z in ((4.5, 5.0), (8.0, 4.7), (12.0, 4.8), (16.5, 4.6)):
        bunting(y, z)
    for x, y in ((-3.2, 8.0), (3.0, 8.5)):
        lamp(x, y)
    for x, y in ((2.7, 6.0), (-2.9, 5.0), (3.4, 12)):
        tree(x, y)
    for x, y in ((-4.1, 3.4), (4.15, 7.4), (-4.1, 12.5), (4.1, 2.2)):
        cyl(0.18, 0.28, 0.5, (x, y, 0.25), mat("b5603a", 0.9, 0.15, 10, 0.2), 16)
        leaves((x, y, 0.72), 130, (0.32, 0.32, 0.28), ["3f8a2e", "57a338"], 0.09)
        leaves((x, y, 0.8), 45, (0.32, 0.32, 0.25), ["e83e8c", "ff6fae", "e5352b"], 0.06)


# ---------------------------------------------------------------- characters
def face(head, mood):
    ink = mat("1b1210", 0.25)
    white = mat("ffffff", 0.3, glow=0.35)
    y = -0.335
    for s in (-1, 1):
        ball(0.055, (s * 0.14, y, 0.03), ink, (0.95, 0.22, 1.35), head)
        ball(0.018, (s * 0.14 + 0.018, y - 0.016, 0.068), white, (1, 0.4, 1), head, sub=2)
        tilt = {"flat": 0.0, "happy": 0.04, "shock": 0.06, "angry": -0.05}[mood]
        tube([(s * 0.075, y, 0.145 + tilt * 0.3), (s * 0.15, y - 0.008, 0.17 + tilt), (s * 0.215, y, 0.15 + tilt)], 0.013, ink, head)
        ball(0.05, (s * 0.22, y + 0.012, -0.07), mat("f2a48c", 0.8), (1.1, 0.12, 0.55), head)
    curve = {"flat": -0.012, "happy": -0.055, "shock": 0.0, "angry": 0.03}[mood]
    if mood == "shock":
        ball(0.05, (0, y, -0.12), ink, (0.9, 0.2, 1.15), head)
    else:
        tube([(-0.08, y, -0.11), (0, y - 0.008, -0.11 + curve), (0.08, y, -0.11)], 0.012, ink, head)


def hair(head, style, color):
    m = mat(color, 0.5, 0.15, 12, 0.0)
    ball(0.43, (0, 0.11, 0.13), m, (0.98, 0.8, 0.9), head)

    def lock(points, r):
        tube(points, r, m, head, taper=True)
    # fringe
    for i in range(9):
        x = -0.32 + i * 0.08
        sweep = 0.1 + random.uniform(-0.02, 0.04)
        lock([(x * 0.75 - 0.05, -0.2, 0.46), (x, -0.375, 0.37), (x + sweep, -0.365, 0.2 + random.uniform(-0.03, 0.04))], 0.07)
    # sides and back
    end = {"bob": -0.3, "short": -0.02, "bun": 0.0}[style]
    for i in range(22):
        a = math.radians(-22 + i * 224 / 21)
        c, s = math.cos(a), math.sin(a)
        lock([(0.16 * c, 0.16 * s + 0.04, 0.5), (0.43 * c, 0.42 * s + 0.04, 0.24),
              (0.44 * c, 0.43 * s + 0.03, end + random.uniform(-0.04, 0.04))], 0.095)
    # crown tufts
    for i in range(12):
        a = i * 2.4
        r = 0.04 + 0.02 * i
        lock([(r * 0.3, 0.05, 0.47), (r * math.cos(a), r * math.sin(a), 0.56), (1.7 * r * math.cos(a), 1.7 * r * math.sin(a), 0.47)], 0.085)
    if style == "bun":
        ball(0.2, (0, 0.33, 0.43), m, parent=head)


def person(loc, rot, skin, top, legs, hair_style, hair_col, mood="flat", overalls=None, scale=1.0, swing=0.0):
    root = empty(loc, rot, scale)
    skin_m = mat(skin, 0.55)
    top_m = mat(top, 0.8, 0.1, 40, 0.15)
    top_d = mat(top, 0.85, 0.2, 14, 0.25)
    leg_m = mat(legs, 0.8, 0.12, 40, 0.15)
    stitch = mat("e8c27a", 0.8)
    # legs, shoes
    for s in (-1, 1):
        hip = empty((s * 0.2, 0, 0.9), 0, parent=root)
        hip.rotation_euler.x = s * swing
        box((0.38, 0.4, 0.78), (0, 0, -0.41), leg_m, 0.045, parent=hip)
        box((0.4, 0.42, 0.1), (0, 0, -0.71), leg_m, 0.03, parent=hip)
        box((0.39, 0.5, 0.17), (0, -0.04, -0.815), mat("f3efe6", 0.5), 0.06, parent=hip)
        box((0.4, 0.51, 0.05), (0, -0.04, -0.89), mat("3a3a42", 0.7), 0.015, parent=hip)
        for i in range(3):
            box((0.18, 0.025, 0.022), (0, -0.26 + i * 0.07, -0.725), mat("c9c4b8", 0.6), 0.006, parent=hip)
    # torso
    box((0.82, 0.44, 0.86), (0, 0, 1.33), top_m, 0.06, parent=root)
    box((0.84, 0.46, 0.09), (0, 0, 0.93), top_d, 0.025, parent=root)
    if overalls:
        ov = mat(overalls, 0.8, 0.12, 40, 0.15)
        box((0.85, 0.47, 0.3), (0, 0, 1.03), ov, 0.035, parent=root)
        box((0.56, 0.06, 0.4), (0, -0.23, 1.33), ov, 0.025, parent=root)
        box((0.3, 0.025, 0.19), (0, -0.265, 1.31), ov, 0.015, parent=root)
        box((0.27, 0.012, 0.012), (0, -0.281, 1.385), stitch, 0.003, parent=root)
        for s in (-1, 1):
            box((0.11, 0.035, 0.34), (s * 0.23, -0.232, 1.64), ov, 0.012, (0, -s * 0.12, 0), root)
            box((0.11, 0.035, 0.6), (s * 0.23, 0.232, 1.48), ov, 0.012, (0, s * 0.2, 0), root)
            cyl(0.045, 0.045, 0.03, (s * 0.21, -0.275, 1.49), mat("e0a93a", 0.25, metal=1), 16, (math.pi / 2, 0, 0), root)
    # hood and drawstrings
    tube([(-0.33, -0.08, 1.75), (-0.24, 0.24, 1.72), (0, 0.33, 1.68), (0.24, 0.24, 1.72), (0.33, -0.08, 1.75)], 0.09, top_m, root)
    tube([(-0.3, -0.12, 1.76), (0, -0.24, 1.7), (0.3, -0.12, 1.76)], 0.055, top_d, root)
    for s in (-1, 1):
        tube([(s * 0.08, -0.25, 1.7), (s * 0.1, -0.29, 1.58), (s * 0.09, -0.285, 1.46)], 0.013, mat("f3efe6", 0.6), root)
    # arms
    for s in (-1, 1):
        sh = empty((s * 0.62, 0, 1.69), 0, parent=root)
        sh.rotation_euler = (-s * swing, -s * 0.07, 0)
        box((0.38, 0.4, 0.62), (0, 0, -0.24), top_m, 0.07, parent=sh)
        box((0.4, 0.42, 0.1), (0, 0, -0.57), top_d, 0.035, parent=sh)
        box((0.35, 0.37, 0.2), (0, 0, -0.71), skin_m, 0.07, parent=sh)
    # head
    head = empty((0, -0.01, 2.14), 0, parent=root)
    cyl(0.14, 0.14, 0.16, (0, 0, -0.36), skin_m, 20, parent=head)
    box((0.7, 0.66, 0.66), (0, 0, 0), skin_m, 0.22, parent=head)
    face(head, mood)
    hair(head, hair_style, hair_col)
    return root


def balloon(x, y, z, anchor):
    red = mat("e0141f", 0.16)
    ball(0.33, (x, y, z), red, (1, 1, 1.18))
    cyl(0.07, 0.02, 0.09, (x, y, z - 0.42), red, 12)
    mid = ((x + anchor[0]) / 2 + random.uniform(-0.2, 0.2), (y + anchor[1]) / 2, (z + anchor[2]) / 2 - 0.1)
    tube([(x, y, z - 0.46), mid, anchor], 0.006, mat("f4f1ea", 0.5))


# ---------------------------------------------------------------- sky, light, camera
def sky():
    w = bpy.data.worlds.new("sky")
    scene.world = w
    w.use_nodes = True
    nt = w.node_tree
    n = nt.nodes
    geo = n.new("ShaderNodeTexCoord")
    sep = n.new("ShaderNodeSeparateXYZ")
    nt.links.new(geo.outputs["Generated"], sep.inputs[0])
    grad = n.new("ShaderNodeValToRGB")
    e = grad.color_ramp.elements
    e[0].position, e[0].color = 0.0, lin("cfeaf7")
    e[1].position, e[1].color = 0.6, lin("0a55c4")
    mid = grad.color_ramp.elements.new(0.22)
    mid.color = lin("4fa8ee")
    nt.links.new(sep.outputs["Z"], grad.inputs["Fac"])
    mapping = n.new("ShaderNodeMapping")
    mapping.inputs["Scale"].default_value = (1, 1, 2.2)
    nt.links.new(geo.outputs["Generated"], mapping.inputs["Vector"])
    noise = n.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 2.6
    noise.inputs["Detail"].default_value = 12
    noise.inputs["Roughness"].default_value = 0.62
    nt.links.new(mapping.outputs["Vector"], noise.inputs["Vector"])
    cloud = n.new("ShaderNodeValToRGB")
    cloud.color_ramp.elements[0].position = 0.52
    cloud.color_ramp.elements[1].position = 0.6
    nt.links.new(noise.outputs["Fac"], cloud.inputs["Fac"])
    mix = n.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    nt.links.new(cloud.outputs["Color"], mix.inputs["Factor"])
    nt.links.new(grad.outputs["Color"], mix.inputs["A"])
    mix.inputs["B"].default_value = lin("fdf8f0")
    bg = n["Background"]
    nt.links.new(mix.outputs["Result"], bg.inputs["Color"])
    bg.inputs["Strength"].default_value = 0.75


def light():
    sun = bpy.data.lights.new("sun", "SUN")
    sun.energy = 4.8
    sun.color = (1.0, 0.86, 0.66)
    sun.angle = math.radians(2.5)
    o = bpy.data.objects.new("sun", sun)
    o.rotation_euler = (math.radians(38), math.radians(-48), 0)
    COL.objects.link(o)
    fill = bpy.data.lights.new("fill", "AREA")
    fill.energy = 35
    fill.size = 3
    fill.color = (0.8, 0.88, 1.0)
    f = bpy.data.objects.new("fill", fill)
    f.location = (1.5, -2.5, 2.6)
    f.rotation_euler = (math.radians(80), 0, math.radians(30))
    COL.objects.link(f)


def camera():
    cam = bpy.data.cameras.new("cam")
    cam.lens = 31
    cam.sensor_fit = "VERTICAL"
    cam.sensor_height = 36
    cam.dof.use_dof = True
    cam.dof.aperture_fstop = 2.6
    o = bpy.data.objects.new("cam", cam)
    o.location = (1.0, -4.1, 2.65)
    target = Vector((-0.1, 0.3, 1.72))
    o.rotation_euler = (target - o.location).to_track_quat("-Z", "Y").to_euler()
    cam.dof.focus_distance = (Vector((0, -0.35, 2.14)) - o.location).length
    COL.objects.link(o)
    scene.camera = o


street()
person((-0.08, 0, 0), math.radians(22), "f0bd94", "e8a317", "2e7a4d", "bob", "241a1c", "flat", overalls="2e7a4d", swing=0.28)
# townsfolk with balloons
for loc, rot, args_, n in (
    ((-1.9, 2.2, 0), 20, ("c98e66", "3d7fd1", "3b3f4c", "short", "5a3620", "happy"), 3),
    ((1.6, 3.0, 0), -25, ("f3c7a2", "d94f70", "54433a", "bun", "8a4a22", "happy"), 2),
    ((1.0, 8.0, 0), 160, ("e9b48c", "f1ead9", "2f4f7a", "short", "9a9a9a", "flat"), 4),
):
    person(loc, math.radians(rot), *args_, swing=0.3)
    for i in range(n):
        balloon(loc[0] + (i - (n - 1) / 2) * 0.42 + (0.25 if loc[0] > 0 else -0.25), loc[1] + random.uniform(-0.2, 0.2),
                3.35 + random.uniform(-0.2, 0.55), (loc[0] + 0.62, loc[1], 1.0))
sky()
light()
camera()

r = scene.render
r.engine = "BLENDER_EEVEE"
r.resolution_x, r.resolution_y, r.resolution_percentage = 1080, 1920, SCALE
r.image_settings.file_format = "PNG"
ee = scene.eevee
ee.taa_render_samples = 32
for attr, value in (("use_raytracing", True), ("use_shadows", True), ("use_fast_gi", True)):
    if hasattr(ee, attr):
        setattr(ee, attr, value)
scene.view_settings.view_transform = "Standard"

for i in range(FRAMES):
    r.filepath = OUT
    t = time.time()
    bpy.ops.render.render(write_still=True)
    print(f"TIME frame{i} {time.time() - t:.1f}s objects={len(scene.objects)}", flush=True)
