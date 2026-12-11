# Baut das World Rally Car des Spiels prozedural in Blender und schreibt js/modelWrcData.js.
# Eigenes Modell (keine Vorlage): runde Karosserie, kantige Kotflügelverbreiterungen,
# großer Heckflügel, Mehrspeichen-Felgen, Auspuff mittig im Heck, Cockpit mit Fahrer und Beifahrer.
#
# Aufruf (Blender 4.x, ohne Oberfläche):
#   Blender -b --factory-startup -P tools/build_wrc.py -- js/modelWrcData.js [vorschau.png]
#
# Koordinaten: im Skript wird in Spielkoordinaten gedacht (Meter, +x vorne, +y oben, +z rechts,
# Boden bei y = 0). B() rechnet in Blender-Koordinaten um (x vorne, y links, z oben).
import bpy
import bmesh
import math
import os
import sys
import numpy as np
from mathutils import Vector, Matrix

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import model_export as mx

args = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
DST = args[0] if args else None
PREVIEW = args[1] if len(args) > 1 else None

# Hauptmaße (m), passend zu CARS.wrc
AXLE_F = 1.25                  # Vorderachse
AXLE_R = AXLE_F - 2.493        # Hinterachse (Radstand 2493 mm)
TIRE_R = 0.33                  # Reifenradius
TIRE_W = 0.205                 # Reifenbreite (Schotter)
TRACK_HALF = 0.805             # halbe Spurweite (Radmitte)
RIM_R = 0.19                   # 15-Zoll-Felge
BODY_BOTTOM = 0.25             # Unterkante der Karosserie: viel Bodenfreiheit für Sprünge
FLARE_OUT = 0.9375             # Außenkante der Verbreiterung (Breite 1875 mm)
DECAL_RECT = (-0.05, 0.56, 0.55, 0.82)   # Startnummernfeld an der Tür: x0, y0, x1, y1

# Vorschaufarben (im Spiel setzt js/bodyWrc.js die Farben der gewählten Lackierung)
COLORS = {
    'carpaint': (0.93, 0.93, 0.95), 'livery1': (0.05, 0.16, 0.45), 'livery2': (0.25, 0.6, 0.9),
    'livery3': (0.05, 0.16, 0.45), 'flare': (0.05, 0.16, 0.45), 'black': (0.03, 0.03, 0.03),
    'chrome': (0.75, 0.77, 0.8), 'windowglass': (0.1, 0.14, 0.18), 'clearglass': (0.85, 0.9, 0.95),
    'redglass': (0.7, 0.03, 0.05), 'orangeglass': (1.0, 0.55, 0.1), 'interior': (0.17, 0.17, 0.18),
    'seat': (0.1, 0.1, 0.11), 'cage': (0.55, 0.57, 0.6), 'suit': (0.08, 0.2, 0.5), 'helmet': (0.95, 0.95, 0.95),
    'visor': (0.05, 0.05, 0.06), 'glove': (0.08, 0.08, 0.08), 'rim': (0.92, 0.92, 0.92), 'tire': (0.06, 0.06, 0.06),
    'brakedisk': (0.4, 0.4, 0.42), 'caliper': (0.75, 0.1, 0.08), 'exhaust': (0.45, 0.42, 0.4),
    'mirror': (0.6, 0.65, 0.7), 'decal': (1, 1, 1), 'paper': (0.95, 0.95, 0.9),
}

bpy.ops.wm.read_factory_settings(use_empty=True)
MATS = {}
OBJS = []


def material(name):
    if name not in MATS:
        m = bpy.data.materials.new(name)
        c = COLORS.get(name, (0.5, 0.5, 0.5))
        m.diffuse_color = (*c, 0.45 if 'glass' in name else 1.0)
        MATS[name] = m
    return MATS[name]


def B(x, y, z):
    """Spiel -> Blender."""
    return Vector((x, -z, y))


def finish(name, part, bm, mats, smooth_angle=38, subdiv=0, bevel=0.0):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    for n in mats:
        o.data.materials.append(material(n))
    if bevel:
        mod = o.modifiers.new('bevel', 'BEVEL')
        mod.width = bevel
        mod.segments = 2
        mod.limit_method = 'ANGLE'
    if subdiv:
        mod = o.modifiers.new('sub', 'SUBSURF')
        mod.levels = subdiv
        mod.render_levels = subdiv
    o['part'] = part
    o['smooth'] = smooth_angle
    OBJS.append(o)
    return o


def single(name, part, mat, build, **kw):
    bm = bmesh.new()
    build(bm)
    return finish(name, part, bm, [mat], **kw)


# ---------------------------------------------------------------- Grundkörper

def add_box(bm, c, s, rot=None):
    """Quader mit Mitte c und Kantenlängen s (Spielkoordinaten); rot: Drehung um z (Nicken) in rad."""
    r = bmesh.ops.create_cube(bm, size=1.0)
    vs = r['verts']
    for v in vs:
        p = Vector((v.co.x * s[0], v.co.z * s[1], -v.co.y * s[2]))   # lokal in Spielachsen
        if rot:
            ca, sa = math.cos(rot), math.sin(rot)
            p = Vector((p.x * ca - p.y * sa, p.x * sa + p.y * ca, p.z))
        v.co = B(c[0] + p.x, c[1] + p.y, c[2] + p.z)
    return vs


def add_cyl(bm, p0, p1, r0, r1=None, seg=16, cap=True):
    """Zylinder (oder Kegelstumpf) von p0 nach p1 (Spielkoordinaten)."""
    r1 = r0 if r1 is None else r1
    a, b = B(*p0), B(*p1)
    d = b - a
    res = bmesh.ops.create_cone(bm, cap_ends=cap, segments=seg, radius1=r0, radius2=r1, depth=d.length)
    rot = d.normalized().to_track_quat('Z', 'Y').to_matrix().to_4x4()
    bmesh.ops.transform(bm, matrix=Matrix.Translation((a + b) / 2) @ rot, verts=res['verts'])
    return res['verts']


def add_sphere(bm, c, r, scale=(1, 1, 1), seg=16):
    res = bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=seg // 2 + 2, radius=1.0)
    for v in res['verts']:
        p = Vector((v.co.x * r * scale[0], v.co.z * r * scale[1], -v.co.y * r * scale[2]))
        v.co = B(c[0] + p.x, c[1] + p.y, c[2] + p.z)
    return res['verts']


def add_prism(bm, poly, z0, z1, mat=0, mat_side=None):
    """Prisma aus einem Umriss poly [(x, y)] in der Seitenansicht, von z0 bis z1."""
    n = len(poly)
    a = [bm.verts.new(B(x, y, z0)) for x, y in poly]
    b = [bm.verts.new(B(x, y, z1)) for x, y in poly]
    faces = [bm.faces.new(a[::-1]), bm.faces.new(b)]
    for f in faces:
        f.material_index = mat
    for i in range(n):
        j = (i + 1) % n
        f = bm.faces.new([a[i], a[j], b[j], b[i]])
        f.material_index = mat if mat_side is None else mat_side
    return a + b


def tube(bm, pts, r, seg=10):
    for p0, p1 in zip(pts, pts[1:]):
        add_cyl(bm, p0, p1, r, seg=seg)
        add_sphere(bm, p1, r, seg=8)


def lerp(a, b, t):
    return a + (b - a) * t


# ---------------------------------------------------------------- Karosserie (Loft + Unterteilung)
# Stationen: x, Unterkante, halbe Breite, Gürtellinie, halbe Breite dort, Oberkante Mitte,
# halbe Dachbreite, Abschnitt (bestimmt Scheiben und Lackfelder bis zur nächsten Station)
STATIONS = [
    (2.080, 0.30, 0.66, 0.60, 0.58, 0.62, 0.36, 'nose'),
    (2.060, 0.27, 0.78, 0.70, 0.71, 0.73, 0.46, 'nose'),
    (2.000, 0.25, 0.81, 0.77, 0.76, 0.795, 0.60, 'hood'),
    (1.800, 0.25, 0.845, 0.85, 0.80, 0.875, 0.66, 'hood'),
    (1.450, 0.25, 0.85, 0.92, 0.81, 0.945, 0.68, 'hood'),
    (1.100, 0.25, 0.855, 0.965, 0.815, 0.99, 0.68, 'hood'),
    (0.780, 0.25, 0.86, 0.995, 0.815, 1.02, 0.66, 'hood'),
    (0.560, 0.25, 0.86, 1.005, 0.81, 1.05, 0.60, 'ws'),
    (0.300, 0.25, 0.86, 1.01, 0.80, 1.20, 0.60, 'ws'),
    (0.050, 0.25, 0.86, 1.015, 0.795, 1.34, 0.585, 'ws'),
    (-0.230, 0.25, 0.86, 1.02, 0.79, 1.425, 0.565, 'roof'),
    (-0.420, 0.25, 0.86, 1.02, 0.79, 1.45, 0.56, 'bpillar'),
    (-0.520, 0.25, 0.86, 1.02, 0.79, 1.455, 0.56, 'roof'),
    (-1.000, 0.25, 0.86, 1.02, 0.79, 1.455, 0.555, 'cpillar'),
    (-1.560, 0.25, 0.855, 1.02, 0.785, 1.425, 0.53, 'rearwin'),
    (-1.760, 0.25, 0.85, 1.015, 0.78, 1.27, 0.55, 'rearwin'),
    (-1.930, 0.26, 0.84, 1.005, 0.77, 1.10, 0.60, 'tail'),
    (-2.020, 0.27, 0.82, 0.98, 0.74, 1.01, 0.60, 'tail'),
    (-2.080, 0.30, 0.76, 0.93, 0.68, 0.95, 0.50, 'tail'),
]
# Bänder einer Seite von unten nach oben (Profilpunkte k0 … k7)
BANDS = ['low', 'low', 'mid', 'shoulder', 'side', 'rail', 'top', 'centre']


def sweep_y(x):
    """Grenze des unteren Farbfelds: steigt von vorne nach hinten (Schwung der Lackierung)."""
    return lerp(0.50, 0.80, (2.0 - x) / 4.0)


def profile(st):
    x, bot, w, belt, wb, top, wt, _ = st
    sw = min(max(sweep_y(x), bot + 0.13), belt - 0.14)
    pts = [
        (w - 0.07, bot),                                   # k0 Unterkante
        (w - 0.01, bot + 0.09),                            # k1
        (w, sw),                                           # ks Grenze Farbfeld
        (w - 0.012, belt - 0.07),                          # k3 Schulter
        (wb, belt),                                        # k4 Gürtellinie
        (lerp(wb, wt, 0.86), lerp(belt, top, 0.86)),       # k5 Oberkante Seitenscheibe
        (lerp(wb, wt, 0.95) - 0.01, lerp(belt, top, 0.965)),  # k5p Dachholm / A-Säule
        (wt * 0.72, top - 0.004),                          # k6 Dachkante
    ]
    return pts


def band_material(kind, band):
    if band == 'low':
        return 'livery1'
    if band == 'mid':
        return 'carpaint'
    if band == 'shoulder':
        return 'livery2'
    if band == 'side':
        return 'windowglass' if kind in ('ws', 'roof') else 'carpaint'
    if band == 'rail':
        return 'carpaint'
    if band == 'top':
        return 'windowglass' if kind in ('ws', 'rearwin') else 'carpaint'
    # Mitte: Scheiben, Dach- und Haubenstreifen
    if kind in ('ws', 'rearwin'):
        return 'windowglass'
    return 'livery3' if kind in ('hood', 'roof', 'bpillar', 'cpillar') else 'carpaint'


def build_body():
    bm = bmesh.new()
    mats = ['carpaint', 'livery1', 'livery2', 'livery3', 'windowglass']
    rings = []
    for st in STATIONS:
        x, top = st[0], st[5]
        pts = profile(st)
        right = [bm.verts.new(B(x, y, z)) for z, y in pts]
        left = [bm.verts.new(B(x, y, -z)) for z, y in pts]
        centre = bm.verts.new(B(x, top, 0))
        rings.append((left, right, centre))
    for i in range(len(rings) - 1):
        kind = STATIONS[i][7]
        (l0, r0, c0), (l1, r1, c1) = rings[i], rings[i + 1]
        for side, (a, b) in (('r', (r0, r1)), ('l', (l0, l1))):
            seq_a = a + [c0]
            seq_b = b + [c1]
            for j in range(len(seq_a) - 1):
                q = [seq_a[j], seq_b[j], seq_b[j + 1], seq_a[j + 1]]
                if side == 'l':
                    q = q[::-1]
                f = bm.faces.new(q if i % 1 == 0 else q)
                f.material_index = mats.index(band_material(kind, BANDS[j]))
    # Front und Heck schließen: Bänder quer über die Stirnfläche, damit die Farbfelder sauber umlaufen
    for k, kind in ((0, 'nose'), (len(rings) - 1, 'tail')):
        l, r, c = rings[k]
        for j in range(len(r) - 1):
            q = [l[j], l[j + 1], r[j + 1], r[j]]
            f = bm.faces.new(q)
            f.material_index = mats.index(band_material(kind, BANDS[j]))
        f = bm.faces.new([l[-1], c, r[-1]])
        f.material_index = mats.index(band_material(kind, 'centre'))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return finish('body', 'body', bm, mats, smooth_angle=60, subdiv=2)


# ---------------------------------------------------------------- Kotflügelverbreiterungen (kantig)

def arch_inner(ax):
    """Kantiger Radausschnitt um die Achse ax (Seitenansicht)."""
    return [(ax + 0.47, BODY_BOTTOM - 0.01), (ax + 0.47, 0.47), (ax + 0.35, 0.70), (ax + 0.15, 0.785),
            (ax - 0.15, 0.785), (ax - 0.35, 0.70), (ax - 0.47, 0.47), (ax - 0.47, BODY_BOTTOM - 0.01)]


def arch_outer(ax, front):
    # vorne läuft die Verbreiterung in die Stoßstange, hinten in den Heckstoßfänger
    out = [(ax + 0.60, BODY_BOTTOM - 0.01), (ax + 0.60, 0.55), (ax + 0.45, 0.85), (ax + 0.18, 0.92),
           (ax - 0.18, 0.92), (ax - 0.45, 0.85), (ax - 0.60, 0.55), (ax - 0.60, BODY_BOTTOM - 0.01)]
    return out


def build_flares():
    bm = bmesh.new()
    for ax, front in ((AXLE_F, True), (AXLE_R, False)):
        inner, outer = arch_inner(ax), arch_outer(ax, front)
        for s in (1, -1):
            z_in = 0.80 * s
            # Außenfläche: am Ausschnitt ganz außen, zum Rand hin schräg nach innen (kantige Fase)
            ai = [bm.verts.new(B(x, y, FLARE_OUT * s)) for x, y in inner]
            ao = [bm.verts.new(B(x, y, (FLARE_OUT - 0.055) * s)) for x, y in outer]
            bi = [bm.verts.new(B(x, y, z_in)) for x, y in inner]
            bo = [bm.verts.new(B(x, y, z_in - 0.02 * s)) for x, y in outer]
            for i in range(len(inner) - 1):
                for q in ([ai[i], ai[i + 1], ao[i + 1], ao[i]],      # Außenfläche
                          [bi[i], bi[i + 1], ai[i + 1], ai[i]],      # Radlauf
                          [ao[i], ao[i + 1], bo[i + 1], bo[i]]):     # Anschluss an die Karosserie
                    bm.faces.new(q if s > 0 else q[::-1])
            for q in ([ai[0], ao[0], bo[0], bi[0]], [ai[-1], bi[-1], bo[-1], ao[-1]]):
                bm.faces.new(q if s > 0 else q[::-1])
    # Seitenschweller zwischen den Verbreiterungen
    for s in (1, -1):
        x0, x1 = AXLE_F - 0.60, AXLE_R + 0.60
        add_box(bm, ((x0 + x1) / 2, BODY_BOTTOM + 0.055, 0.86 * s), (x0 - x1, 0.11, 0.10))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return finish('flares', 'body', bm, ['flare'], smooth_angle=30)


def inside(poly, x, y):
    c = False
    n = len(poly)
    for i in range(n):
        x0, y0 = poly[i]
        x1, y1 = poly[(i + 1) % n]
        if (y0 > y) != (y1 > y) and x < x0 + (y - y0) * (x1 - x0) / (y1 - y0):
            c = not c
    return c


def cut_arches_bm(body):
    bpy.context.view_layer.objects.active = body
    for m in list(body.modifiers):
        bpy.ops.object.modifier_apply(modifier=m.name)
    bm = bmesh.new()
    bm.from_mesh(body.data)
    holes = []
    for ax in (AXLE_F, AXLE_R):
        poly = [(x, y) for x, y in arch_inner(ax)]
        # etwas größer als der sichtbare Ausschnitt; nach unten offen
        cx = ax
        big = [(cx + (x - cx) * 1.06, y + (0.02 if y > 0.5 else 0)) for x, y in poly]
        big = [(big[0][0], -1.0)] + big[1:-1] + [(big[-1][0], -1.0)]
        holes.append(big)
    kill = []
    for f in bm.faces:
        c = f.calc_center_median()
        x, y, z = c.x, c.z, -c.y
        if abs(z) > 0.35 and any(inside(h, x, y) for h in holes):
            kill.append(f)
    bmesh.ops.delete(bm, geom=kill, context='FACES')
    bm.to_mesh(body.data)
    bm.free()


def build_wheelwells():
    """Schwarze Radhäuser, damit man durch die Ausschnitte nicht ins Auto sieht."""
    bm = bmesh.new()
    for ax in (AXLE_F, AXLE_R):
        poly = arch_inner(ax)
        for s in (1, -1):
            z0, z1 = 0.42 * s, 0.84 * s
            a = [bm.verts.new(B(x, y, z0)) for x, y in poly]
            b = [bm.verts.new(B(x, y, z1)) for x, y in poly]
            for i in range(len(poly) - 1):
                bm.faces.new([a[i], a[i + 1], b[i + 1], b[i]])
            bm.faces.new(a)
    return finish('wells', 'body', bm, ['black'], smooth_angle=30)


# ---------------------------------------------------------------- Anbauteile

BVH = None


def patch(bm, quad, side, offset=0.004, nu=10, nv=6):
    """Fläche auf die Karosserie projiziert: quad = vier Ecken (y, z) in der Ansicht von vorne
    (side 'front', Strahl nach hinten) oder von hinten ('rear'); Abstand offset über dem Lack."""
    d = Vector((-1, 0, 0)) if side == 'front' else Vector((1, 0, 0))
    x0 = 2.6 if side == 'front' else -2.6
    grid = []
    for i in range(nu + 1):
        row = []
        for j in range(nv + 1):
            u, v = i / nu, j / nv
            (y0, z0), (y1, z1), (y2, z2), (y3, z3) = quad
            y = (1 - v) * ((1 - u) * y0 + u * y1) + v * ((1 - u) * y3 + u * y2)
            z = (1 - v) * ((1 - u) * z0 + u * z1) + v * ((1 - u) * z3 + u * z2)
            hit, nrm, _, _ = BVH.ray_cast(B(x0, y, z), Vector((d.x, 0, 0)))
            row.append(bm.verts.new(hit + nrm * offset) if hit is not None else None)
        grid.append(row)
    for i in range(nu):
        for j in range(nv):
            q = [grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1]]
            if all(q):
                bm.faces.new(q)


def build_details():
    parts = {}

    def bm_for(mat):
        if mat not in parts:
            parts[mat] = bmesh.new()
        return parts[mat]

    blk = bm_for('black')
    # Unterboden
    add_box(blk, (0.0, BODY_BOTTOM + 0.01, 0), (4.0, 0.02, 1.6))
    # Frontsplitter, Lufteinlässe, Kühlergrill
    add_prism(blk, [(1.86, 0.23), (2.14, 0.23), (2.14, 0.25), (1.86, 0.27)], -0.86, 0.86)
    # Kühlergrill (Trapez) und Lufteinlässe auf die Bugfläche projiziert
    patch(blk, [(0.45, -0.40), (0.45, 0.40), (0.61, 0.47), (0.61, -0.47)], 'front')
    patch(blk, [(0.29, -0.56), (0.29, 0.56), (0.40, 0.52), (0.40, -0.52)], 'front')
    for s in (1, -1):
        patch(blk, [(0.29, 0.62 * s), (0.29, 0.77 * s), (0.45, 0.74 * s), (0.45, 0.60 * s)], 'front')
    # Kennzeichenhalter vorne / hinten
    add_box(blk, (2.088, 0.36, 0), (0.012, 0.13, 0.54))
    add_box(blk, (-2.085, 0.62, 0), (0.012, 0.13, 0.54))
    # Heckdiffusor mit Finnen
    add_prism(blk, [(-2.12, 0.26), (-1.75, 0.25), (-1.75, 0.28), (-2.12, 0.38)], -0.75, 0.75)
    for zf in (-0.5, -0.17, 0.17, 0.5):
        add_prism(blk, [(-2.12, 0.26), (-1.85, 0.26), (-2.12, 0.38)], zf - 0.008, zf + 0.008)
    # Auspuff mittig, im Heckstoßfänger eingelassen (über dem Diffusor)
    add_box(blk, (-2.07, 0.46, 0), (0.05, 0.14, 0.22))          # Blende
    ex = bm_for('exhaust')
    add_cyl(ex, (-1.95, 0.46, 0), (-2.11, 0.46, 0), 0.052, seg=20, cap=False)
    add_cyl(blk, (-2.0, 0.46, 0), (-2.10, 0.46, 0), 0.044, seg=20)  # dunkles Rohrinneres
    # Motorhaube: Luftauslässe und Dachhutze
    for s in (1, -1):
        add_box(blk, (1.42, 0.955, 0.33 * s), (0.30, 0.025, 0.20), rot=0.18)
    add_box(blk, (0.86, 1.025, 0), (0.18, 0.02, 0.45), rot=0.1)
    add_prism(blk, [(-0.10, 1.425), (-0.45, 1.448), (-0.45, 1.51), (-0.25, 1.505)], -0.13, 0.13)
    # Seitenspiegel
    for s in (1, -1):
        add_box(blk, (0.48, 1.05, 0.84 * s), (0.08, 0.03, 0.10))
        add_box(bm_for('livery3'), (0.44, 1.11, 0.92 * s), (0.10, 0.11, 0.17))
        add_box(bm_for('mirror'), (0.386, 1.11, 0.925 * s), (0.005, 0.085, 0.14))
    # Scheinwerfer und Rückleuchten
    for s in (1, -1):
        # Scheinwerfer an der Ecke zwischen Bug und Haube, Rückleuchten am Heck (projiziert)
        lamp = [(0.62, 0.36 * s), (0.64, 0.76 * s), (0.75, 0.72 * s), (0.71, 0.40 * s)]
        patch(bm_for('black'), lamp, 'front', 0.003)
        patch(bm_for('clearglass'), [(y + 0.012 * k, z * 0.97) for (y, z), k in zip(lamp, (1, 1, -1, -1))],
              'front', 0.006)
        patch(bm_for('chrome'), [(0.655, 0.58 * s), (0.66, 0.70 * s), (0.71, 0.68 * s), (0.70, 0.58 * s)],
              'front', 0.008)
        patch(bm_for('redglass'), [(0.82, 0.52 * s), (0.80, 0.76 * s), (0.96, 0.70 * s), (0.97, 0.56 * s)],
              'rear', 0.004)
        add_box(bm_for('orangeglass'), (1.85, 0.62, 0.86 * s), (0.08, 0.025, 0.02))
    # Heckflügel: Dachspoiler, Hauptblatt, zweites Blatt, große Endplatten, Halter
    paint = bm_for('livery3')
    add_prism(paint, [(-1.48, 1.435), (-1.80, 1.415), (-1.82, 1.435), (-1.50, 1.465)], -0.58, 0.58)
    foil = [(-1.78, 1.30), (-1.92, 1.315), (-2.10, 1.335), (-2.14, 1.345), (-2.08, 1.355), (-1.90, 1.345),
            (-1.78, 1.325)]
    add_prism(blk, foil, -0.78, 0.78)
    foil2 = [(x - 0.02, y + 0.075) for x, y in [(-1.92, 1.30), (-2.05, 1.315), (-2.15, 1.34), (-2.10, 1.345),
                                                (-1.95, 1.33)]]
    add_prism(blk, foil2, -0.76, 0.76)
    plate = [(-1.66, 1.40), (-1.80, 1.24), (-2.12, 1.22), (-2.19, 1.27), (-2.19, 1.46), (-1.95, 1.47),
             (-1.75, 1.46)]
    for s in (1, -1):
        add_prism(paint, plate, 0.775 * s, 0.79 * s)
        add_prism(blk, [(-1.84, 1.04), (-1.90, 1.04), (-1.90, 1.31), (-1.84, 1.31)], 0.25 * s, 0.27 * s)
    # Scheibenwischer
    add_box(blk, (0.48, 1.06, -0.12), (0.02, 0.012, 0.62), rot=0.0)
    add_box(blk, (-1.72, 1.29, 0), (0.012, 0.01, 0.40))
    # Abschlepphaken
    add_box(bm_for('caliper'), (2.10, 0.30, 0.45), (0.06, 0.02, 0.03))
    add_box(bm_for('caliper'), (-2.10, 0.41, -0.45), (0.06, 0.02, 0.03))
    # Rallyestreifen über der Windschutzscheibe wird über das Glasmaterial gelöst (Schatten): keine

    objs = []
    for mat, bm in parts.items():
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        objs.append(finish('det_' + mat, 'body', bm, [mat], smooth_angle=35))
    return objs


# ---------------------------------------------------------------- Innenraum, Fahrer, Beifahrer

def build_interior():
    parts = {}

    def bm_for(mat):
        if mat not in parts:
            parts[mat] = bmesh.new()
        return parts[mat]

    it = bm_for('interior')
    add_box(it, (-0.3, 0.33, 0), (2.4, 0.04, 1.55))                  # Boden
    add_box(it, (0.66, 0.84, 0), (0.30, 0.16, 1.55), rot=-0.25)        # Armaturenbrett
    add_box(it, (0.55, 0.96, -0.40), (0.10, 0.12, 0.42), rot=0.5)      # Hutze über den Instrumenten
    add_box(it, (0.30, 0.55, 0), (0.62, 0.28, 0.22))                   # Mittelkonsole
    add_box(it, (0.82, 0.60, 0), (0.10, 0.50, 1.55))                   # Spritzwand
    add_box(it, (-1.35, 0.70, 0), (0.08, 0.75, 1.55))                  # Trennwand hinten (Reserverad)
    blk = bm_for('black')
    add_cyl(blk, (0.12, 0.62, 0.0), (0.0, 0.98, 0.0), 0.012, seg=8)     # sequenzieller Schalthebel
    add_sphere(blk, (0.0, 0.98, 0.0), 0.03)
    add_cyl(blk, (-0.05, 0.60, 0.04), (-0.12, 0.92, 0.04), 0.014, seg=8)  # hydraulische Handbremse
    add_box(blk, (0.60, 0.88, 0.40), (0.06, 0.06, 0.35), rot=-0.3)      # Bedienfeld Beifahrer
    # Schalensitze
    for z in (-0.38, 0.38):
        st = bm_for('seat')
        add_box(st, (-0.55, 0.44, z), (0.50, 0.10, 0.48))
        add_box(st, (-0.82, 0.80, z), (0.12, 0.75, 0.50), rot=-0.22)
        for s in (1, -1):
            add_box(st, (-0.60, 0.55, z + 0.23 * s), (0.45, 0.18, 0.04))
            add_box(st, (-0.80, 0.88, z + 0.23 * s), (0.12, 0.55, 0.05), rot=-0.22)
    # Überrollkäfig
    cg = bm_for('cage')
    r = 0.022
    for s in (1, -1):
        z = 0.70 * s
        tube(cg, [(0.62, 0.95, 0.66 * s), (0.0, 1.30, 0.53 * s), (-0.45, 1.36, 0.50 * s), (-1.25, 1.34, 0.50 * s),
                  (-1.30, 0.40, 0.66 * s)], r)
        tube(cg, [(-0.45, 1.36, 0.50 * s), (-0.48, 0.40, 0.68 * s)], r)
        tube(cg, [(0.62, 0.95, 0.66 * s), (0.70, 0.40, 0.70 * s)], r)
        tube(cg, [(0.62, 0.62, 0.70 * s), (-0.45, 0.65, 0.72 * s)], r)          # Türkreuz
        tube(cg, [(0.62, 0.40, 0.70 * s), (-0.45, 0.80, 0.72 * s)], r)
    tube(cg, [(-0.45, 1.36, -0.50), (-0.45, 1.36, 0.50)], r)
    tube(cg, [(-0.45, 1.36, -0.50), (-1.30, 0.40, 0.66)], r)
    tube(cg, [(0.0, 1.30, -0.53), (0.0, 1.30, 0.53)], r)
    # Fahrer (links) und Beifahrer (rechts)
    for z, driver in ((-0.38, True), (0.38, False)):
        suit = bm_for('suit')
        add_box(suit, (-0.52, 0.56, z), (0.36, 0.14, 0.34))                    # Becken
        add_box(suit, (-0.62, 0.84, z), (0.22, 0.48, 0.38), rot=-0.25)         # Oberkörper
        for s in (1, -1):
            add_cyl(suit, (-0.40, 0.58, z + 0.10 * s), (0.05, 0.62, z + 0.11 * s), 0.065, seg=10)  # Oberschenkel
            add_cyl(suit, (0.05, 0.62, z + 0.11 * s), (0.38, 0.42, z + 0.11 * s), 0.05, seg=10)    # Unterschenkel
        add_sphere(bm_for('helmet'), (-0.62, 1.17, z), 0.135, (1.08, 1.05, 0.95))
        add_box(bm_for('visor'), (-0.505, 1.17, z), (0.04, 0.08, 0.20), rot=0.2)
        add_box(bm_for('black'), (-0.70, 1.06, z), (0.14, 0.06, 0.30))           # Nackenstütze
        if driver:
            for s in (1, -1):
                hand = (0.16, 0.95, z + 0.16 * s)
                add_cyl(suit, (-0.58, 1.02, z + 0.19 * s), (-0.25, 0.86, z + 0.21 * s), 0.045, seg=8)
                add_cyl(suit, (-0.25, 0.86, z + 0.21 * s), hand, 0.04, seg=8)
                add_sphere(bm_for('glove'), hand, 0.045)
        else:
            # Beifahrer liest den Aufschrieb
            for s in (1, -1):
                hand = (-0.18, 0.80, z + 0.10 * s)
                add_cyl(suit, (-0.58, 1.02, z + 0.19 * s), (-0.35, 0.78, z + 0.20 * s), 0.045, seg=8)
                add_cyl(suit, (-0.35, 0.78, z + 0.20 * s), hand, 0.04, seg=8)
                add_sphere(bm_for('glove'), hand, 0.045)
            add_box(bm_for('paper'), (-0.16, 0.83, z), (0.16, 0.012, 0.22), rot=0.5)

    objs = []
    for mat, bm in parts.items():
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        objs.append(finish('int_' + mat, 'interior', bm, [mat], smooth_angle=40))

    # Lenkrad (eigener Teil, dreht sich): Kranz, drei Speichen, Nabe
    sw = bmesh.new()
    c = Vector((0.20, 0.95, -0.38))
    axis = Vector((-math.cos(0.45), math.sin(0.45), 0))        # Lenksäule zum Fahrer geneigt
    up = Vector((math.sin(0.45), math.cos(0.45), 0))
    right = Vector((0, 0, 1))
    n = 24
    R, rr = 0.175, 0.018
    for i in range(n):
        a0, a1 = 2 * math.pi * i / n, 2 * math.pi * (i + 1) / n
        p0 = c + (up * math.cos(a0) + right * math.sin(a0)) * R
        p1 = c + (up * math.cos(a1) + right * math.sin(a1)) * R
        add_cyl(sw, tuple(p0), tuple(p1), rr, seg=8)
    for a in (math.pi / 2, -math.pi / 2, math.pi):
        p = c + (up * math.cos(a) + right * math.sin(a)) * R
        add_cyl(sw, tuple(c), tuple(p), 0.014, seg=6)
    add_cyl(sw, tuple(c + axis * 0.03), tuple(c - axis * 0.04), 0.045, seg=12)
    objs.append(finish('steer', 'steer', sw, ['black'], smooth_angle=40))
    col = bmesh.new()
    add_cyl(col, tuple(c - axis * 0.04), tuple(c - axis * 0.25), 0.02, seg=8)   # Lenksäule (steht fest)
    objs.append(finish('column', 'interior', col, ['black'], smooth_angle=40))
    return objs


# ---------------------------------------------------------------- Rad (vorne rechts)

def build_wheel():
    """Schotterreifen mit Profilblöcken, Mehrspeichenfelge (sechs Y-Speichen), Bremse."""
    cx, cy, cz = AXLE_F, TIRE_R, TRACK_HALF
    objs = []
    ring = lambda r, z, a: (cx + r * math.cos(a), cy + r * math.sin(a), z)
    # Reifen: Profil im Querschnitt um die Achse gedreht
    t = bmesh.new()
    sec = [(RIM_R + 0.005, -TIRE_W / 2 + 0.01), (0.27, -TIRE_W / 2 - 0.005), (0.315, -TIRE_W / 2 + 0.005),
           (TIRE_R - 0.012, -TIRE_W / 2 + 0.03), (TIRE_R - 0.012, TIRE_W / 2 - 0.03), (0.315, TIRE_W / 2 - 0.005),
           (0.27, TIRE_W / 2 + 0.005), (RIM_R + 0.005, TIRE_W / 2 - 0.01)]
    n = 48
    rows = []
    for i in range(n):
        a = 2 * math.pi * i / n
        rows.append([t.verts.new(B(*ring(r, cz + z, a))) for r, z in sec])
    for i in range(n):
        a, b = rows[i], rows[(i + 1) % n]
        for j in range(len(sec) - 1):
            t.faces.new([a[j], a[j + 1], b[j + 1], b[j]])
    # Stollen
    blocks = 30
    for i in range(blocks):
        a = 2 * math.pi * i / blocks
        for k, zc in enumerate((-0.05, 0.05)):
            aa = a + (math.pi / blocks if k else 0)
            add_box(t, ring(TIRE_R - 0.006, cz + zc, aa), (0.05, 0.016, 0.075), rot=aa + math.pi / 2)
    bmesh.ops.recalc_face_normals(t, faces=t.faces)
    objs.append(finish('tire', 'wheel', t, ['tire'], smooth_angle=50))
    # Felge: Bett, Horn, Speichen, Nabe, Zentralmutter
    rim = bmesh.new()
    face_z = cz + 0.045      # Felgenstern liegt außen
    add_cyl(rim, (cx, cy, cz - TIRE_W / 2 + 0.01), (cx, cy, cz + TIRE_W / 2 - 0.005), RIM_R, seg=40, cap=False)
    add_cyl(rim, (cx, cy, cz + TIRE_W / 2 - 0.005), (cx, cy, cz + TIRE_W / 2 + 0.008), RIM_R + 0.012,
            RIM_R + 0.004, seg=40, cap=False)
    add_cyl(rim, (cx, cy, face_z - 0.03), (cx, cy, face_z + 0.012), 0.062, seg=24)        # Nabe
    add_cyl(rim, (cx, cy, face_z + 0.012), (cx, cy, face_z + 0.03), 0.034, seg=6)         # Zentralmutter
    for i in range(6):
        a = 2 * math.pi * i / 6 + math.pi / 2
        root = ring(0.055, face_z + 0.005, a)
        fork = ring(0.105, face_z + 0.0, a)
        add_cyl(rim, root, fork, 0.019, 0.016, seg=8)
        for d in (-0.16, 0.16):
            tip = ring(RIM_R - 0.006, face_z - 0.035, a + d)
            add_cyl(rim, fork, tip, 0.015, 0.012, seg=8)
    objs.append(finish('rim', 'wheel', rim, ['rim'], smooth_angle=45))
    # Bremsscheibe und Sattel hinter der Felge
    br = bmesh.new()
    add_cyl(br, (cx, cy, cz - 0.06), (cx, cy, cz - 0.03), 0.15, seg=32)
    objs.append(finish('disc', 'wheel', br, ['brakedisk'], smooth_angle=45))
    ca = bmesh.new()
    add_box(ca, (cx - 0.12, cy + 0.06, cz - 0.045), (0.07, 0.14, 0.05), rot=-0.5)
    objs.append(finish('caliper', 'wheel', ca, ['caliper'], smooth_angle=30))
    return objs


# ---------------------------------------------------------------- Zusammenbau

body = build_body()
cut_arches_bm(body)
_bm = bmesh.new()
_bm.from_mesh(body.data)
from mathutils.bvhtree import BVHTree
BVH = BVHTree.FromBMesh(_bm)
build_flares()
build_wheelwells()
build_details()
build_interior()
wheel_objs = build_wheel()

# Kennzeichenflächen (das Spiel setzt eigene Schilder darauf)
PLATES = [
    {'center': [2.094, 0.36, 0.0], 'normal': [1.0, 0.0, 0.0], 'width': 0.52, 'height': 0.11, 'depth': 0.0},
    {'center': [-2.091, 0.62, 0.0], 'normal': [-1.0, 0.0, 0.0], 'width': 0.52, 'height': 0.11, 'depth': 0.0},
]


def apply_all(o):
    bpy.context.view_layer.objects.active = o
    for m in list(o.modifiers):
        bpy.ops.object.modifier_apply(modifier=m.name)
    mod = o.modifiers.new('tri', 'TRIANGULATE')
    bpy.ops.object.modifier_apply(modifier=mod.name)
    for o2 in bpy.context.selected_objects:
        o2.select_set(False)
    o.select_set(True)
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(o['smooth']))
    o.select_set(False)


def render_preview(path):
    # Restliche drei Räder nur für die Vorschau
    for o in wheel_objs:
        for fx, fz in ((1, -1), (0, 1), (0, -1)):
            c = o.copy()
            c.data = o.data
            bpy.context.collection.objects.link(c)
            m = Matrix.Identity(4)
            if fz < 0:
                m = Matrix.Scale(-1, 4, Vector((0, 1, 0)))
            if not fx:
                m = Matrix.Translation((AXLE_R - AXLE_F, 0, 0)) @ m
            c.matrix_world = m
    scene = bpy.context.scene
    scene.render.engine = 'BLENDER_WORKBENCH'
    scene.display.shading.color_type = 'MATERIAL'
    scene.display.shading.light = 'STUDIO'
    scene.display.shading.show_shadows = True
    scene.display.shading.show_cavity = True
    scene.render.resolution_x, scene.render.resolution_y = 1200, 800
    scene.render.film_transparent = False
    scene.world = bpy.data.worlds.new('w')
    cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam'))
    scene.collection.objects.link(cam)
    scene.camera = cam
    cam.data.lens = 50
    views = {'a': (5.5, -4.5, 2.2), 'b': (-5.5, 4.0, 2.5), 'c': (0.01, -7.0, 0.8), 'd': (-6.5, -0.01, 1.2),
             'e': (6.5, 0.01, 1.0), 'f': (1.8, -1.6, 1.25), 'g': tuple(B(-0.45, 1.18, -0.38))}
    base, ext = os.path.splitext(path)
    for k, pos in views.items():
        cam.location = pos
        target = Vector((0 if k != 'f' else -0.5, 0, 0.75 if k != 'f' else 0.8))
        if k == 'g':
            target = B(9, 0.9, -0.38)
            cam.data.lens = 18
        else:
            cam.data.lens = 50
        cam.rotation_euler = (target - Vector(pos)).to_track_quat('-Z', 'Y').to_euler()
        scene.render.filepath = base + '_' + k + ext
        bpy.ops.render.render(write_still=True)


if PREVIEW:
    render_preview(PREVIEW)

if DST:
    mx.to_game = lambda p: (lambda q: np.stack([q[:, 0], q[:, 2], -q[:, 1]], axis=1))(
        np.asarray(p, dtype=np.float64).reshape(-1, 3))
    packer = mx.Packer()
    wheel_center = np.array([AXLE_F, TIRE_R, TRACK_HALF])
    for o in OBJS:
        apply_all(o)
        pos, nrm, _, mats = mx.triangles(o)
        mats = np.array(mats)
        for mat in np.unique(mats):
            sel = mats == mat
            packer.add(o['part'], str(mat), pos[sel], nrm[sel])
        if o.name == 'body':
            sel = mx.decal_mask(pos, nrm, DECAL_RECT) & np.isin(mats, ['carpaint', 'livery1', 'livery2'])
            for side, mask in (('R', pos[:, 0, 2] > 0), ('L', pos[:, 0, 2] <= 0)):
                m = sel & mask
                unit = nrm[m] / np.linalg.norm(nrm[m], axis=2, keepdims=True)
                packer.add('decal' + side, 'decal', pos[m] + unit * 0.003, unit)
    steer_center, steer_axis = mx.steering_axis(packer.points('steer'))
    steer_rot = mx.rot_to_x(steer_axis)

    def transform(part, p, n):
        if part == 'wheel':
            return p - wheel_center, n
        if part == 'steer':
            return (p - steer_center) @ steer_rot.T, n @ steer_rot.T
        return p, n

    packer.write(DST, 'WRC_MODEL_DATA', {
        'plates': PLATES,
        'wheelCenter': wheel_center.round(4).tolist(),
        'wheelRadius': TIRE_R,
        'steering': {'center': steer_center.round(4).tolist(), 'axis': steer_axis.round(4).tolist()},
        'decalRect': DECAL_RECT,
    }, 'tools/build_wrc.py', transform)
