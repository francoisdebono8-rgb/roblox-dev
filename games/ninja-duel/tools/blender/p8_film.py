"""A film of the ninja's figures (tools/blender/p8_flips.py), to look at them moving: a run, the leap, the figure, the landing,
then the same slowly.

    python3 tools/blender/p8_film.py FLIPS.blend CLIPS.json FILM.blend     (CLIPS.json: tools/syphodev/clips_dump.luau)
then, where there is a graphics card:  blender -b FILM.blend -a            (writes film.mp4 beside it)
or on the processor alone:             python3 tools/blender/p8_film.py --draw FILM.blend FILM.mp4      (film_cpu.c, about a minute)
"""
import json
import math
import os
import random
import struct
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import warnings; warnings.filterwarnings("ignore", category=DeprecationWarning)  # noqa: E402,E702
import cmu_body as CB  # noqa: E402
import p8_flips as F  # noqa: E402
import syph_author as SA  # noqa: E402

RATE = 30
# the order, what it is called on screen, how he lands
SHOW = [("Front", "SALTO AVANT", "LandSquat"), ("Back", "SALTO ARRIÈRE", "LandThree"), ("Aerial", "ROUE EN L'AIR", "Roll"), ("Side", "SALTO DE CÔTÉ", "LandSkid"),
        ("Butterfly", "PAPILLON", "LandSkid"), ("Cork", "VRILLE", "LandThree"), ("Twist", "TORNADE", "LandSkid"), ("Flash", "CISEAUX", "LandSquat"),
        ("Layout", "SALTO TENDU", "LandThree"), ("Glide", "BOND", "Roll"), ("Dive", "PLONGEON", "Roll"), ("Double", "DOUBLE SALTO", "LandThree")]
RUNUP, SPEED, G, SLOW = .42, 30.0, 140.0, .4


def dumped(c):
    n = c["frames"]; inv = {v: k for k, v in SA.KEYS.items()}; r = {k: np.array(v, float).reshape(n, 7 if k == "Root" else 4) for k, v in c["joints"].items()}
    return [{inv[k]: (a[i, :3], SA.q_to_R(a[i, 3:7])) if k == "Root" else (np.zeros(3), SA.q_to_R(a[i])) for k, a in r.items()} for i in range(n)], c["fps"]


def main(flips, dump, film):
    import bpy
    from mathutils import Vector
    clips = F.from_blender(flips); game = json.load(open(dump)); run, rfps = dumped(game["Lion.Sprint"])
    ob = bpy.data.objects["NinjaR15"]; sc = bpy.context.scene; ob.animation_data_clear(); ob.animation_data_create()
    act = bpy.data.actions.new("Film"); ob.animation_data.action = act
    at = lambda fr, t: fr[max(0, min(len(fr) - 1, int(round(t * 60))))]

    def shot(name, land, t):
        """(joints, height, how far) `t` seconds after the run-up began."""
        L = clips[name]["length"]; fl, ld = clips[name]["frames"], clips[land]["frames"]
        if t < RUNUP:
            T = run[int(t * rfps) % (len(run) - 1)]; return T, 0.0, SPEED * t
        u = t - RUNUP
        if u < L:
            T = at(fl, u)
            if u < .09:
                T = CB.blend(run[int(RUNUP * rfps) % (len(run) - 1)], T, u / .09)
            return T, .5 * G * u * (L - u), SPEED * t
        w = u - L; T = at(ld, w)
        if w < .08:
            T = CB.blend(fl[-1], T, w / .08)
        far = SPEED * (RUNUP + L)
        if land == "Roll":
            far += SPEED * .85 * w
            if w > clips[land]["length"]:
                k = min(1, (w - clips[land]["length"]) / .1); T = CB.blend(ld[-1], run[int((w - clips[land]["length"]) * rfps + 8) % (len(run) - 1)], k)
        else:
            far += SPEED * .05 * (1 - math.exp(-w / .05))
        return T, 0.0, far

    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.sensor_fit = "VERTICAL"; cam.rotation_mode = "QUATERNION"
    f, marks, last = 0, [], {}
    for name, title, land in SHOW:
        L = clips[name]["length"]; real = RUNUP + L + (.95 if land == "Roll" else .85); start = f
        plan = [("real", i / RATE) for i in range(int(real * RATE))] + [("slow", RUNUP - .03 + i / RATE * SLOW) for i in range(int((L + .2) / SLOW * RATE))]
        marks.append({"title": title, "from": f, "slow": f + int(real * RATE), "to": f + len(plan)})
        for k, (mode, t) in enumerate(plan):
            T, h, far = shot(name, land, t); here = F.TO @ np.array([0, 3.01 + h, -far])
            ob.location = Vector(here.tolist()); ob.keyframe_insert("location", frame=f)
            for j in SA.ORDER:
                pb = ob.pose.bones[j["part1"]]; q = F.bone_turn(ob, pb.name, T[j["name"]][1])
                if pb.name in last and q.dot(last[pb.name]) < 0:
                    q.negate()
                last[pb.name] = q.copy(); pb.rotation_quaternion = q; pb.keyframe_insert("rotation_quaternion", frame=f)
            B = np.array(ob.data.bones["LowerTorso"].matrix_local.to_3x3()); hips = ob.pose.bones["LowerTorso"]
            hips.location = Vector((B.T @ F.TO @ T["Root"][0]).tolist()); hips.keyframe_insert("location", frame=f)
            if mode == "real":
                eye = np.array([-27, 8 + .35 * h, -(far + 19)]); to = np.array([0, 4.6 + .82 * h, -(far + 1)]); lens = 47
            else:
                u = (t - RUNUP) / L; a = math.radians(-152 + 70 * u); eye = np.array([14 * math.sin(a), 3.4 + h + 3.6, -far - 14 * math.cos(a)]); to = np.array([0, 3.9 + h, -far]); lens = 36
            e, o = Vector((F.TO @ eye).tolist()), Vector((F.TO @ to).tolist()); cam.location = e; cam.rotation_quaternion = (o - e).to_track_quat("-Z", "Y"); cam.data.lens = lens
            cam.keyframe_insert("location", frame=f); cam.keyframe_insert("rotation_quaternion", frame=f); cam.data.keyframe_insert("lens", frame=f); f += 1
    for a in (act, cam.animation_data.action, cam.data.animation_data.action):
        for c in F.curves(a):
            for p in c.keyframe_points:
                p.interpolation = "LINEAR"
    # no smear across a cut: each shot's first frame is held
    sc.frame_start, sc.frame_end = 0, f - 1; sc.render.fps = RATE
    street(bpy)
    sc.render.engine = "BLENDER_EEVEE"; sc.render.resolution_x, sc.render.resolution_y = 720, 900
    ee = sc.eevee
    for k, v in (("taa_render_samples", 16), ("use_raytracing", False), ("use_shadows", True)):
        if hasattr(ee, k):
            setattr(ee, k, v)
    sc.render.use_motion_blur = False
    sc.view_settings.view_transform = "Standard"; sc.view_settings.look = "None"
    im = sc.render.image_settings
    if hasattr(im, "media_type"):
        im.media_type = "VIDEO"
    im.file_format = "FFMPEG"; sc.render.ffmpeg.format = "MPEG4"; sc.render.ffmpeg.codec = "H264"; sc.render.ffmpeg.constant_rate_factor = "HIGH"
    sc.render.filepath = "//film.mp4"
    bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(film), compress=True)
    json.dump({"fps": RATE, "frames": f, "shots": marks}, open(os.path.splitext(film)[0] + ".json", "w")); print(f, "frames,", round(f / RATE, 1), "seconds")


def street(bpy):
    """A plain street: what tells how high and how fast he goes."""
    from mathutils import Vector
    rnd = random.Random(7); sc = bpy.context.scene

    def mat(name, col, rough=.9):
        m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (*col, 1); b.inputs["Roughness"].default_value = rough
        return m
    wall = [mat("Wall%d" % i, c) for i, c in enumerate(((.60, .42, .20), (.66, .52, .34), (.36, .42, .50)))]; roof = [mat("Tile%d" % i, c) for i, c in enumerate(((.10, .30, .46), (.62, .20, .10), (.16, .38, .24)))]
    wood, leaf, glass = mat("Wood", (.20, .11, .06)), mat("Leaf", (.10, .34, .08)), mat("Glass", (.05, .12, .22), .3)

    def box(at, size, m, turn=0.0):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(F.TO @ np.array(at, float)).tolist()); o = bpy.context.object; o.scale = (size[0], size[2], size[1]); o.rotation_euler = (0, 0, turn); o.data.materials.append(m)
        return o
    g = mat("Stone", (.62, .56, .46)); nt = g.node_tree; b = nt.nodes["Principled BSDF"]
    v = nt.nodes.new("ShaderNodeTexVoronoi"); v.feature = "DISTANCE_TO_EDGE"; v.inputs["Scale"].default_value = .34; c = nt.nodes.new("ShaderNodeTexCoord"); r = nt.nodes.new("ShaderNodeValToRGB")
    r.color_ramp.elements[0].position, r.color_ramp.elements[1].position = .02, .06; r.color_ramp.elements[0].color, r.color_ramp.elements[1].color = (.17, .15, .14, 1), (.40, .345, .27, 1)
    nt.links.new(c.outputs["Object"], v.inputs["Vector"]); nt.links.new(v.outputs["Distance"], r.inputs["Fac"]); nt.links.new(r.outputs["Color"], b.inputs["Base Color"])
    bpy.ops.mesh.primitive_plane_add(size=600, location=(0, 0, 0)); bpy.context.object.data.materials.append(g)
    z = 40
    for side in (1, -1):
        z = 44
        while z > -130:
            w, h, d = rnd.uniform(15, 22), rnd.choice((13, 18, 24)), 16; x = side * (24 + d / 2) if side > 0 else side * (58 + d / 2); k = rnd.randrange(3)
            box((x, h / 2, z - w / 2), (d, h, w), wall[k]); face = x - side * d / 2
            box((x, h + .6, z - w / 2), (d + 4, 1.2, w + 3), roof[rnd.randrange(3)]); box((x, h + 2.4, z - w / 2), (d * .7, 2.6, w * .75), roof[k])
            for y in range(4, int(h) - 1, 6):
                for q in (.28, .72):
                    box((face - side * .1, y + .6, z - w * q), (.5, 3, 3.2), glass); box((face - side * .06, y + .6, z - w * q), (.5, 3.8, 4.0), wood)
            z -= w + rnd.uniform(1, 4)
    for i in range(9):
        zz = 24 - i * 17; box((13, 5, zz), (.5, 10, .5), wood); box((12.2, 9.6, zz), (2.4, .3, .3), wood); l = box((11.4, 8.4, zz), (1.2, 1.5, 1.2), mat("Lamp%d" % i, (.95, .35, .08)))
        if i % 2:
            box((19, 3.5, zz - 8), (1.2, 7, 1.2), wood)
            for dx, dy, dz, s in ((0, 9, 0, 4.4), (1.8, 7.6, 1.5, 3.2), (-1.6, 8, -1.8, 3.4)):
                bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=s, location=(F.TO @ np.array([19 + dx, dy, zz - 8 + dz], float)).tolist()); bpy.context.object.data.materials.append(leaf)
    s = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); s.data.energy = 3.0; s.data.angle = .02; s.data.color = (1, .93, .82); s.rotation_euler = (.75, -.45, .5); sc.collection.objects.link(s)
    w = bpy.data.worlds.new("Sky"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.34, .60, .92, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .62; sc.world = w


def stones(n=1024, cell=3.0, per=16):
    """The street's stones, a square that repeats: colours as square roots."""
    from scipy.spatial import cKDTree
    rng = np.random.default_rng(3); k = round(n / per / cell); g = (np.stack(np.meshgrid(np.arange(k), np.arange(k)), -1).reshape(-1, 2) + rng.uniform(.12, .88, (k * k, 2))) * n / k
    pts = np.concatenate([g + (dx * n, dy * n) for dx in (-1, 0, 1) for dy in (-1, 0, 1)]); tint = np.tile(rng.uniform(.88, 1.1, k * k), 9)
    d, i = cKDTree(pts).query(np.stack(np.meshgrid(np.arange(n), np.arange(n)), -1).reshape(-1, 2) + .5, k=2); e = np.clip((d[:, 1] - d[:, 0]) / per / .34, 0, 1)[:, None]
    c = np.array([.17, .15, .14]) * (1 - e) + np.array([.42, .36, .28]) * tint[i[:, 0]][:, None] * e
    return (np.sqrt(c) * 255).astype(np.uint8).tobytes()


def draw(film, mp4, first=None, last=None):
    """The film without a graphics card: every triangle of the scene goes to film_cpu.c, then to ffmpeg with the names of the figures."""
    import bpy
    bpy.ops.wm.open_mainfile(filepath=os.path.abspath(film)); sc = bpy.context.scene; dg = bpy.context.evaluated_depsgraph_get(); rig = bpy.data.objects["NinjaR15"]
    info = json.load(open(os.path.splitext(film)[0] + ".json")); W, H, SS = 720, 900, 2; still_t, body = [], []
    for o in sc.objects:
        if o.type != "MESH":
            continue
        me = o.evaluated_get(dg).to_mesh(); me.calc_loop_triangles(); v = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get("co", v)
        t = np.empty(len(me.loop_triangles) * 3, np.int32); me.loop_triangles.foreach_get("vertices", t); tri = v.reshape(-1, 3)[t.reshape(-1, 3)]
        m = o.active_material; col = m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value[:3] if m and m.use_nodes and m.node_tree.nodes.get("Principled BSDF") else tuple(m.diffuse_color[:3])
        mat = 1.0 if m.name == "Stone" else 0.0; mine = o.parent == rig
        (body if mine else still_t).append((o, tri, np.tile(np.array([*col, 2.0 if mine else mat], np.float32), (len(tri), 1))))
    world = lambda o, tri: (tri.reshape(-1, 3) @ np.array(o.evaluated_get(dg).matrix_world.to_3x3(), np.float32).T + np.array(o.evaluated_get(dg).matrix_world.translation, np.float32)).reshape(-1, 9)
    ns, nd = sum(len(x[1]) for x in still_t), sum(len(x[1]) for x in body); cam = sc.camera; a, b = first or 0, last or info["frames"]; raw = os.path.splitext(mp4)[0] + ".bin"
    sun = bpy.data.objects["Sun"].matrix_world.to_3x3().col[2]
    with open(raw, "wb") as f:
        f.write(struct.pack("7i3f", W, H, SS, ns, nd, b - a, 1024, *sun)); f.write(stones())
        for x in still_t + body:
            f.write(x[2].tobytes())
        for o, tri, _ in still_t:
            f.write(world(o, tri).astype(np.float32).tobytes())
        for q in range(a, b):
            sc.frame_set(q); M = cam.matrix_world; r = M.to_3x3()
            f.write(struct.pack("13f", *M.translation, *r.col[0], *r.col[1], *(-r.col[2]), cam.data.lens / cam.data.sensor_height))
            for o, tri, _ in body:
                f.write(world(o, tri).astype(np.float32).tobytes())
    exe = os.path.join(os.path.dirname(os.path.abspath(mp4)), "film_cpu"); subprocess.run(["gcc", "-O3", "-march=native", "-ffast-math", "-w", "-o", exe, os.path.join(HERE, "film_cpu.c"), "-lm"], check=True)
    font = next(p for p in ("/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf") if os.path.exists(p)); texts = []
    say = lambda t, x, y, size, col, on: texts.append("drawtext=fontfile=%s:text='%s':x=%s:y=%s:fontsize=%d:fontcolor=%s:borderw=5:bordercolor=0x14110f:enable='between(n,%d,%d)'" % (font, t.replace("'", "\u2019"), x, y, size, col, *on))
    for s in info["shots"]:
        say(s["title"], "(w-tw)/2", "58", 58, "white", (s["from"] - a, s["to"] - a - 1)); say("au ralenti", "(w-tw)/2", "128", 32, "0xffc94d", (s["slow"] - a, s["to"] - a - 1))
    half = a + (b - a) // 2; jobs = [subprocess.Popen("%s %s %d %d | ffmpeg -y -loglevel error -f rawvideo -pix_fmt rgb24 -s %dx%d -r %d -i - -c:v libx264 -preset ultrafast -qp 6 -pix_fmt yuv444p %s.%d.mkv" % (exe, raw, u, v, W, H, info["fps"], raw, k), shell=True) for k, (u, v) in enumerate(((0, half - a), (half - a, b - a)))]
    assert all(j.wait() == 0 for j in jobs)
    open(raw + ".txt", "w").write("".join("file '%s.%d.mkv'\n" % (os.path.abspath(raw), k) for k in (0, 1)))
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", raw + ".txt", "-vf", ",".join(texts), "-c:v", "libx264", "-preset", "slow", "-crf", "20", "-pix_fmt", "yuv420p", "-movflags", "+faststart", mp4], check=True)
    for x in (raw, raw + ".txt", raw + ".0.mkv", raw + ".1.mkv"):
        os.remove(x)
    print(ns, "still triangles,", nd, "on the body,", b - a, "frames ->", mp4)


if __name__ == "__main__":
    if sys.argv[1] == "--draw":
        draw(sys.argv[2], sys.argv[3], *(int(x) for x in sys.argv[4:6]))
    else:
        main(*sys.argv[1:4])
