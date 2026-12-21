"""Bâtir dans Blender un modèle sorti de Studio (OUTILLEUR, 21/12, DEC-064 / DEC-065).

L'autre moitié de tools/envoi/extraire_studio.luau. Studio range la forme de chaque
pièce en JSON dans des StringValue (ServerStorage.NDExtract.<nom>), export_rbxm
écrit ce dossier sur le Mac, et ce script, lancé dans Blender en arrière-plan
(execute_blender_code_for_cli), le relit avec tools/envoi/rbxm.py et bâtit :

  - un objet par pièce, à sa place, sous un Empty au nom du modèle ;
  - une MeshPart lue avec ses sommets, ses faces et ses UV ; une MeshPart refusée
    par Roblox (le mesh n'est pas au compte) devient une boîte grise à sa place,
    marquée « refusee » ;
  - une Part devient sa forme (bloc, boule, cylindre, coin) ;
  - un matériau par couleur.

1 stud = 1 unité Blender. Repère : Roblox (x, y, z) -> Blender (-x, z, y), le même que
celui de layered_wear.py (Blender -> Roblox : (-x, z, y)), une rotation.

    build(rbxm_path, out_dir, render=True) -> {nom: {"blend": …, "png": …, "pieces": …, "refusees": …}}

Le .blend est le départ du travail de l'ANIMATEUR (échelle, nettoyage, couleurs, ombres) ;
l'export FBX et l'envoi suivent la chaîne de tools/envoi/README.md.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import rbxm  # noqa: E402


# ------------------------------------------------------------------ pure part (tested without Blender)

def extractions(path):
    """{model name: its parsed JSON} from an .rbxm written by export_rbxm."""
    with open(path, "rb") as f:
        cls, props, parents = rbxm.read(f.read())
    kids = {}
    for k, p in parents.items():
        kids.setdefault(p, []).append(k)
    out = {}
    for ref, c in cls.items():
        if c != "Folder":
            continue
        chunks = [k for k in kids.get(ref, []) if cls.get(k) == "StringValue"]
        if not chunks:
            continue
        chunks.sort(key=lambda k: props[k].get("Name", ""))
        text = "".join(props[k].get("Value", "") for k in chunks)
        try:
            out[props[ref].get("Name", str(ref))] = json.loads(text)
        except ValueError:
            continue
    return out


def to_blender(p):
    """Roblox (x, y, z) -> Blender (-x, z, y)."""
    return (-p[0], p[2], p[1])


def place(cf, local):
    """A point of a part's own space, in the world (Roblox), from its CFrame components."""
    x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf
    lx, ly, lz = local
    return (x + r00 * lx + r01 * ly + r02 * lz,
            y + r10 * lx + r11 * ly + r12 * lz,
            z + r20 * lx + r21 * ly + r22 * lz)


def box(size):
    sx, sy, sz = (s / 2 for s in size)
    v = [(-sx, -sy, -sz), (sx, -sy, -sz), (sx, sy, -sz), (-sx, sy, -sz),
         (-sx, -sy, sz), (sx, -sy, sz), (sx, sy, sz), (-sx, sy, sz)]
    f = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (2, 3, 7, 6), (1, 2, 6, 5), (0, 4, 7, 3)]
    return v, f


def wedge(size):
    """Roblox's WedgePart: the slope runs from the top of the back (+z) to the bottom of the front (-z)."""
    sx, sy, sz = (s / 2 for s in size)
    v = [(-sx, -sy, -sz), (sx, -sy, -sz), (sx, -sy, sz), (-sx, -sy, sz), (-sx, sy, sz), (sx, sy, sz)]
    f = [(0, 1, 2, 3), (3, 2, 5, 4), (0, 4, 5, 1), (0, 3, 4), (1, 5, 2)]
    return v, f


def cylinder(size, n=16):
    """Roblox's cylinder lies along x."""
    length, radius = size[0], min(size[1], size[2]) / 2
    v = []
    for side in (-1, 1):
        for k in range(n):
            a = 2 * math.pi * k / n
            v.append((side * length / 2, radius * math.cos(a), radius * math.sin(a)))
    f = [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))]
    for k in range(n):
        f.append((k, (k + 1) % n, n + (k + 1) % n, n + k))
    return v, f


def ball(size, rings=8, segs=16):
    r = min(size) / 2
    v = [(0, -r, 0)]
    for i in range(1, rings):
        t = math.pi * i / rings - math.pi / 2
        for k in range(segs):
            a = 2 * math.pi * k / segs
            v.append((r * math.cos(t) * math.cos(a), r * math.sin(t), r * math.cos(t) * math.sin(a)))
    v.append((0, r, 0))
    top = len(v) - 1
    f = [(0, 1 + (k + 1) % segs, 1 + k) for k in range(segs)]
    for i in range(rings - 2):
        a0, a1 = 1 + i * segs, 1 + (i + 1) * segs
        for k in range(segs):
            f.append((a0 + k, a0 + (k + 1) % segs, a1 + (k + 1) % segs, a1 + k))
    last = 1 + (rings - 2) * segs
    f += [(last + k, last + (k + 1) % segs, top) for k in range(segs)]
    # (built inward) turned outward
    return v, [tuple(reversed(x)) for x in f]


def geometry(part):
    """(vertices in the part's own space, faces, uvs per face corner or None, refused?) of one piece."""
    mesh = part.get("mesh")
    if mesh:
        native = mesh.get("native") or [1, 1, 1]
        size = part["size"]
        k = [size[i] / native[i] if native[i] else 1 for i in range(3)]
        flat = mesh["v"]
        v = [(flat[i] * k[0], flat[i + 1] * k[1], flat[i + 2] * k[2]) for i in range(0, len(flat), 3)]
        fl = mesh["f"]
        f = [tuple(fl[i:i + 3]) for i in range(0, len(fl), 3)]
        uv = mesh.get("uv")
        uvs = [(uv[i], 1 - uv[i + 1]) for i in range(0, len(uv), 2)] if uv else None
        return v, f, uvs, False
    shape = part.get("shape", "Block")
    if part.get("refused"):
        v, f = box(part["size"])
        return v, f, None, True
    if shape == "Wedge" or shape == "CornerWedge":
        v, f = wedge(part["size"])
    elif shape == "Cylinder":
        v, f = cylinder(part["size"])
    elif shape == "Ball":
        v, f = ball(part["size"])
    else:
        v, f = box(part["size"])
    return v, f, None, False


def world(part):
    """(Blender vertices, faces, uvs, refused) of one piece, placed."""
    v, f, uvs, refused = geometry(part)
    placed = [to_blender(place(part["cf"], p)) for p in v]
    return placed, f, uvs, refused


# ------------------------------------------------------------------ Blender

def build(rbxm_path, out_dir, render=True):
    import bpy  # noqa: PLC0415 (inside Blender only)
    from mathutils import Vector  # noqa: PLC0415

    done = {}
    for name, data in extractions(rbxm_path).items():
        bpy.ops.wm.read_factory_settings(use_empty=True)
        sc = bpy.context.scene
        root = bpy.data.objects.new(name, None)
        sc.collection.objects.link(root)
        root["source"] = data.get("source") or ""
        root["units"] = "1 stud = 1 unité Blender ; Roblox (x,y,z) -> Blender (-x,z,y)"
        mats = {}
        lo, hi = [1e9] * 3, [-1e9] * 3
        refused = 0
        for i, part in enumerate(data.get("parts", [])):
            v, f, uvs, ref = world(part)
            refused += ref
            me = bpy.data.meshes.new(f"{part['name']}_{i:03d}")
            me.from_pydata(v, [], f)
            if uvs and len(uvs) == len(me.loops):
                layer = me.uv_layers.new(name="UVMap")
                for li, uv in enumerate(uvs):
                    layer.data[li].uv = uv
            me.validate()
            me.update()
            ob = bpy.data.objects.new(me.name, me)
            ob.parent = root
            sc.collection.objects.link(ob)
            ob["roblox_class"] = part.get("class", "")
            if part.get("meshId"):
                ob["roblox_mesh"] = part["meshId"]
            if ref:
                ob["refusee"] = part.get("refused", "")
            col = (0.6, 0.6, 0.6) if ref else tuple(part.get("color", (0.7, 0.7, 0.7)))
            key = ("refusee",) if ref else tuple(round(c, 3) for c in col)
            if key not in mats:
                m = bpy.data.materials.new("refusee" if ref else "c_%02x%02x%02x" % tuple(int(c * 255) for c in col))
                m.use_nodes = True
                bsdf = m.node_tree.nodes.get("Principled BSDF")
                bsdf.inputs["Base Color"].default_value = (*col, 1)
                if ref:
                    bsdf.inputs["Alpha"].default_value = 0.35
                mats[key] = m
            me.materials.append(mats[key])
            for p in v:
                for a in range(3):
                    lo[a] = min(lo[a], p[a])
                    hi[a] = max(hi[a], p[a])
        os.makedirs(out_dir, exist_ok=True)
        blend = os.path.join(out_dir, f"{name}.blend")
        bpy.ops.wm.save_as_mainfile(filepath=blend)
        rec = {"blend": blend, "pieces": len(data.get("parts", [])), "refusees": refused,
               "taille": [round(hi[a] - lo[a], 2) for a in range(3)]}
        if render and data.get("parts"):
            centre = Vector(((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, (lo[2] + hi[2]) / 2))
            extent = max(hi[a] - lo[a] for a in range(3))
            cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
            sc.collection.objects.link(cam)
            eye = centre + Vector((1.0, -1.25, 0.75)).normalized() * extent * 1.9
            cam.location = eye
            cam.rotation_euler = (centre - eye).to_track_quat("-Z", "Y").to_euler()
            sc.camera = cam
            sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
            sun.rotation_euler = (math.radians(50), 0, math.radians(30))
            sc.collection.objects.link(sun)
            sc.render.engine = "BLENDER_WORKBENCH"
            sc.display.shading.color_type = "MATERIAL"
            sc.display.shading.light = "STUDIO"
            sc.render.resolution_x, sc.render.resolution_y = 900, 900
            png = os.path.join(out_dir, f"{name}.png")
            sc.render.filepath = png
            bpy.ops.render.render(write_still=True)
            rec["png"] = png
        done[name] = rec
    return done
