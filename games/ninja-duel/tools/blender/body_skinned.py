"""(25/12, François: « peu importe la tenue, le corps doit être entier », « fais juste un modèle
toi-même ») The game's own R15 body: Roblox's blocky body at the standard sizes (outfit_models.REF,
so every outfit modelled on it fits), but each arm and each leg ONE skinned mesh that bends at the
elbow and the knee (Roblox's skinned MeshParts: 1 to 4 bones a vertex), the way Roblox's own
skinned bodies do, instead of two rigid blocks that open a notch when they turn.

Each limb is a rounded box (the blocky body's section, its edges softened) lofted from the shoulder
(the hip) to the end of the hand (the foot), with dense rings round the joints; a vertex's weight
goes from the upper bone to the lower one over a band round the joint, smoothstepped. The ring of
the joint itself is pushed out a touch on its outer side and in on its inner side (a real elbow:
the point of the elbow, the fold) so the bent arm keeps its volume instead of pinching.

  python3 body_skinned.py board <out dir>      the bend board: the arm and the leg at 0, 45, 90, 130 deg
"""
import math
import os
import sys

import bpy
from mathutils import Vector, Matrix

sys.path.insert(0, os.path.dirname(__file__))
import outfit_models as M  # noqa: E402

SEG = 8          # points per rounded corner arc
ROUND = .16      # the section's corner radius (studs, standard body)


def section(w, d, r=ROUND):
    """A rounded rectangle w x d (x, z), counter-clockwise from +x, as 2D points."""
    pts = []
    hw, hd = w / 2 - r, d / 2 - r
    for cx, cz, a0 in ((hw, hd, 0), (-hw, hd, 90), (-hw, -hd, 180), (hw, -hd, 270)):
        for k in range(SEG + 1):
            a = math.radians(a0 + 90 * k / SEG)
            pts.append((cx + r * math.cos(a), cz + r * math.sin(a)))
    return pts


def smooth(x):
    x = max(0.0, min(1.0, x))
    return x * x * (3 - 2 * x)


def limb(name, x, top, joint, end, w, d, band, hand=None, bend_front=True):
    """One limb mesh from y=top down to y=end, bending at y=joint; weights for groups
    upper/lower (and hand below `hand` = (y, band))."""
    me = bpy.data.meshes.new(name)
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    sec = section(w, d)
    n = len(sec)
    # the rings: sparse along the bones, dense round the joints
    ys = set()
    for k in range(9):
        ys.add(top + (joint + band * 1.4 - top) * k / 8)
    for k in range(-8, 9):
        ys.add(joint + band * 1.4 * k / 8)
    lo = hand[0] if hand else end
    for k in range(7):
        ys.add(joint - band * 1.4 + (lo - (joint - band * 1.4)) * k / 6)
    if hand:
        for k in range(-3, 4):
            ys.add(hand[0] + hand[1] * k / 3)
        for k in range(4):
            ys.add(hand[0] - hand[1] + (end - (hand[0] - hand[1])) * k / 3)
    ys = sorted(ys, reverse=True)
    verts, faces, wts = [], [], []
    front = -1 if bend_front else 1      # the side the limb folds toward (-z: the front)
    for y in ys:
        t = (joint - y) / band            # -1 above the joint band, +1 below
        u = smooth((t + 1) / 2)           # weight of the lower bone
        bulge = math.exp(-(t * 1.2) ** 2)
        wh = 0.0
        if hand:
            th = (hand[0] - y) / hand[1]
            wh = smooth((th + 1) / 2)
        for (px, pz) in sec:
            z = pz
            # the elbow's point out behind, the fold drawn in at the front (knee: the opposite)
            if z * front < 0:
                z += -front * .025 * bulge * (abs(pz) / (d / 2))
            verts.append(Vector((x + px, y, z)))
            wl = u * (1 - wh)
            wts.append((1 - u, wl, wh))
    rings = len(ys)
    for i in range(rings - 1):
        for j in range(n):
            a, b = i * n + j, i * n + (j + 1) % n
            c, e = (i + 1) * n + (j + 1) % n, (i + 1) * n + j
            faces.append((a, e, c, b))
    # the caps
    faces.append(tuple(range(n - 1, -1, -1)))
    faces.append(tuple((rings - 1) * n + j for j in range(n)))
    me.from_pydata([tuple(v) for v in verts], [], faces)
    me.update()
    for p in me.polygons:
        p.use_smooth = True
    g = [ob.vertex_groups.new(name=nm) for nm in ("upper", "lower", "hand")]
    for i, (a, b, c) in enumerate(wts):
        for gi, wv in enumerate((a, b, c)):
            if wv > 1e-4:
                g[gi].add([i], wv, 'REPLACE')
    return ob


def to_blender_space(ob):
    # Roblox frame (x right, y up, z back) -> Blender (x, -z... y up -> z up)
    ob.matrix_world = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))


def build_arm(x0=0.0):
    S_up, S_lo, S_h = M.REF["RightUpperArm"], M.REF["RightLowerArm"], M.REF["RightHand"]
    cu, cl, ch = M.REST["RightUpperArm"][1], M.REST["RightLowerArm"][1], M.REST["RightHand"][1]
    top, joint, wrist, end = cu + S_up[1] / 2, cu - S_up[1] / 2, cl - S_lo[1] / 2, ch - S_h[1] / 2
    return limb("arm", x0, top, joint, end, S_up[0], S_up[2], .2, hand=(wrist, .06)), (top, joint, wrist, end)


def build_leg(x0=0.0):
    S_up, S_lo, S_f = M.REF["RightUpperLeg"], M.REF["RightLowerLeg"], M.REF["RightFoot"]
    cu, cl, cf = M.REST["RightUpperLeg"][1], M.REST["RightLowerLeg"][1], M.REST["RightFoot"][1]
    top, joint, ankle, end = cu + S_up[1] / 2, cu - S_up[1] / 2, cl - S_lo[1] / 2, cf - S_f[1] / 2
    return limb("leg", x0, top, joint, end, S_up[0], S_up[2], .2, hand=(ankle, .06), bend_front=False), (top, joint, ankle, end)


def pose(ob, joint, angle, sign):
    """Linear blend skinning by hand (as Roblox does it): the lower bone and the hand turn
    `angle` about x through the joint; each vertex is the blend of its bones' transforms."""
    R = Matrix.Translation((0, joint, 0)) @ Matrix.Rotation(math.radians(angle) * sign, 4, 'X') @ Matrix.Translation((0, -joint, 0))
    g = {vg.index: vg.name for vg in ob.vertex_groups}
    for v in ob.data.vertices:
        w = {g[e.group]: e.weight for e in v.groups}
        up = w.get("upper", 0.0)
        rest = 1 - up
        v.co = v.co * up + (R @ v.co) * rest if rest > 0 else v.co
    ob.data.update()


def frame(scn, cam, ob, out, view):
    bb = [ob.matrix_world @ Vector(c) for c in ob.bound_box]
    c = sum(bb, Vector()) / 8
    d = {"profil": Vector((9, 0, 0)), "face": Vector((2.5, -9, 1)), "dessus": Vector((7, -5, 5))}[view]
    cam.location = c + d
    cam.rotation_euler = (c - cam.location).to_track_quat('-Z', 'Y').to_euler()
    cam.data.type = 'ORTHO'; cam.data.ortho_scale = 4.2
    scn.render.filepath = out
    bpy.ops.render.render(write_still=True)


def board(dst):
    os.makedirs(dst, exist_ok=True)
    from PIL import Image
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scn = bpy.context.scene
    mat = bpy.data.materials.new("skin")
    mat.use_nodes = True
    bs = mat.node_tree.nodes["Principled BSDF"]
    bs.inputs["Base Color"].default_value = (0.91, 0.73, 0.55, 1)
    bs.inputs["Roughness"].default_value = .6
    eng = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items]
    scn.render.engine = 'BLENDER_EEVEE_NEXT' if 'BLENDER_EEVEE_NEXT' in eng else 'BLENDER_EEVEE'
    scn.render.resolution_x, scn.render.resolution_y = 500, 600
    w = bpy.data.worlds.new("w"); scn.world = w; w.use_nodes = True
    w.node_tree.nodes["Background"].inputs["Color"].default_value = (.85, .85, .88, 1)
    w.node_tree.nodes["Background"].inputs["Strength"].default_value = .6
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", 'SUN'))
    scn.collection.objects.link(sun); sun.rotation_euler = (math.radians(55), math.radians(10), math.radians(60)); sun.data.energy = 4
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    scn.collection.objects.link(cam); scn.camera = cam
    rows = []
    for kind, builder, sign in (("bras", build_arm, 1), ("jambe", build_leg, -1)):
        for view in ("profil", "face"):
            tiles = []
            for a in (0, 45, 90, 130):
                for o in list(bpy.data.objects):
                    if o.type == 'MESH':
                        bpy.data.objects.remove(o)
                ob, (top, joint, wrist, end) = builder(0.0)
                ob.data.materials.append(mat)
                pose(ob, joint, a if kind == "bras" else a * .9, sign)
                to_blender_space(ob)
                f = os.path.join(dst, "_%s_%s_%d.png" % (kind, view, a))
                frame(scn, cam, ob, f, view)
                tiles.append(Image.open(f).convert("RGB"))
            row = Image.new("RGB", (500 * 4, 600), "white")
            for i, t in enumerate(tiles):
                row.paste(t, (500 * i, 0))
            rows.append(row)
    W = Image.new("RGB", (2000, 600 * len(rows)), "white")
    for i, r in enumerate(rows):
        W.paste(r, (0, 600 * i))
    W.thumbnail((1600, 1920))
    W.save(os.path.join(dst, "planche-coude-genou.jpg"), quality=85)
    print("BOARD", dst)


if __name__ == "__main__":
    if sys.argv[1] == "board":
        board(sys.argv[2])


# ------------------------------------------------------------------ the export (Roblox's R15 skinned body)
# Roblox's skinned character: an armature whose bones carry the R15 part names (Root > HumanoidRootNode
# > LowerTorso > UpperTorso > RightUpperArm > RightLowerArm > RightHand; LowerTorso > RightUpperLeg >
# RightLowerLeg > RightFoot), and one mesh per body part, named after it, each skinned to its own
# bone and its neighbours'. A limb is lofted whole and cut at its joint rings: both sides of a cut
# share the same ring and the same weights, so the seam never opens when the joint turns.
# (seen in Studio: the FBX import flips x, a mesh made at +x came in on the left) Right is made at -x
PARTS = {"Right": -1.5, "Left": 1.5}


def limb_parts(side, kind):
    x = PARTS[side] if kind == "Arm" else PARTS[side] / 3
    if kind == "Arm":
        up, lo, en = side + "UpperArm", side + "LowerArm", side + "Hand"
    else:
        up, lo, en = side + "UpperLeg", side + "LowerLeg", side + "Foot"
    S_up, S_lo, S_e = M.REF[up], M.REF[lo], M.REF[en]
    cu, cl, ce = M.REST[up][1], M.REST[lo][1], M.REST[en][1]
    top, joint, wrist, end = cu + S_up[1] / 2, cu - S_up[1] / 2, cl - S_lo[1] / 2, ce - S_e[1] / 2
    ob = limb(side + kind, x, top, joint, end, S_up[0], S_up[2], .2, hand=(wrist, .06), bend_front=(kind == "Arm"))
    return ob, (up, lo, en), (top, joint, wrist, end)


def split(ob, names, ys):
    """Three meshes cut at the joint ring and the wrist (ankle) ring, named after the parts, their
    vertex groups renamed after the bones."""
    import bmesh
    rename = dict(zip(("upper", "lower", "hand"), names))
    for vg in ob.vertex_groups:
        vg.name = rename[vg.name]
    top, joint, wrist, end = ys
    out = []
    # the limb's own ends (shoulder, hand) keep their caps: they are outside the cut ranges' inner ends
    for name, (y0, y1) in zip(names, ((top + 1, joint), (joint, wrist), (wrist, end - 1))):
        o = ob.copy(); o.data = ob.data.copy(); o.name = name; o.data.name = name
        bpy.context.scene.collection.objects.link(o)
        bm = bmesh.new(); bm.from_mesh(o.data)
        kill = [v for v in bm.verts if not (y1 - 1e-4 <= v.co.y <= y0 + 1e-4)]
        bmesh.ops.delete(bm, geom=kill, context='VERTS')
        # (seen in Studio: a cap across the cut turned with the joint and stuck out as shards) the cut
        # stays open: the neighbour's ring is the same ring, the tube is closed by its two ends only
        bm.to_mesh(o.data); bm.free()
        out.append(o)
    bpy.data.objects.remove(ob)
    return out


def export(dst):
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    meshes = []
    joints = {}
    for side in ("Right", "Left"):
        for kind in ("Arm", "Leg"):
            ob, names, ys = limb_parts(side, kind)
            x = ob.data.vertices[0].co.x
            joints[names] = (x, ys)
            meshes += split(ob, names, ys)
    # the armature in the Roblox frame (y up), at the standard rig's joints
    arm = bpy.data.armatures.new("Armature")
    ao = bpy.data.objects.new("Armature", arm)
    bpy.context.scene.collection.objects.link(ao)
    bpy.context.view_layer.objects.active = ao
    bpy.ops.object.mode_set(mode='EDIT')
    def bone(name, head, tail, parent=None):
        b = arm.edit_bones.new(name); b.head = head; b.tail = tail
        if parent: b.parent = arm.edit_bones[parent]
        return b
    bone("Root", (0, -.2, 0), (0, .2, 0))
    bone("HumanoidRootNode", (0, -.2, 0), (0, .2, 0), "Root")
    bone("LowerTorso", (0, -.2, 0), (0, .2, 0), "HumanoidRootNode")
    bone("UpperTorso", (0, .2, 0), (0, 1.8, 0), "LowerTorso")
    for (up, lo, en), (x, (top, joint, wrist, end)) in joints.items():
        par = "UpperTorso" if "Arm" in up else "LowerTorso"
        sh = top - .4 if "Arm" in up else top
        bone(up, (x, sh, 0), (x, joint, 0), par)
        bone(lo, (x, joint, 0), (x, wrist, 0), up)
        bone(en, (x, wrist, 0), (x, end, 0), lo)
    bpy.ops.object.mode_set(mode='OBJECT')
    for o in meshes:
        o.parent = ao
        m = o.modifiers.new("Armature", 'ARMATURE'); m.object = ao
    # Roblox frame -> Blender (z up): the whole rig turned once, applied
    R = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
    ao.matrix_world = R
    for o in list(bpy.data.objects):
        o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=dst, use_selection=True, object_types={'ARMATURE', 'MESH'}, add_leaf_bones=False,
                             bake_anim=False, apply_scale_options='FBX_SCALE_UNITS', mesh_smooth_type='FACE', axis_forward='-Z', axis_up='Y')
    print("EXPORT", dst, [o.name for o in meshes])


if __name__ == "__main__" and sys.argv[1] == "export":
    export(sys.argv[2])
