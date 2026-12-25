# (25/12, François: « toi-même ») the window panes of his ROUND houses (the 28.9 and 32.5-stud square boxes of
# manifest.json under a cone, as Shared/RoundMap reads them): his panes are boxes as deep as they are wide,
# centred on the curved wall, and read as blue cubes stuck on it. Each pane of a round house becomes a thin
# plate (0.2) on the wall's tangent, 0.35 out from the wall (the chord of a 6-stud pane on a 14-stud radius
# sinks 0.3 into it). Everything else in his FBX is written back untouched.
#   python3 konoha_v4_rondes.py <manifest.json> <v2 fbx dir> <out dir> [groups…]
import bpy, bmesh, json, math, os, sys
from mathutils import Vector

MAN, SRC, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
FILES = sys.argv[4:] or ["maisons_0", "maisons_1", "maisons_2", "maisons_3"]
os.makedirs(OUT, exist_ok=True)
man = json.load(open(MAN))
ROUND = {h["name"]: (h["c"][0], h["c"][1], h["size"][0]) for h in man["houses"] if abs(h["size"][0] - h["size"][1]) < .1 and h["size"][0] < 34}
print("round houses", len(ROUND))


def islands(bm):
	bm.faces.ensure_lookup_table()
	seen, out = set(), []
	for f in bm.faces:
		if f.index in seen:
			continue
		stack, isl = [f], []
		seen.add(f.index)
		while stack:
			g = stack.pop(); isl.append(g)
			for e in g.edges:
				for h in e.link_faces:
					if h.index not in seen:
						seen.add(h.index); stack.append(h)
		out.append(isl)
	return out


total = 0
for name in FILES:
	bpy.ops.wm.read_factory_settings(use_empty=True)
	bpy.ops.import_scene.fbx(filepath=os.path.join(SRC, "konoha_v2__%s.fbx" % name))
	n = 0
	for ob in bpy.data.objects:
		if ob.type != 'MESH' or "__uni_vitre" not in ob.name:
			continue
		house = ob.name.split("__")[0]
		if house not in ROUND:
			continue
		hx, hy, size = ROUND[house]
		W = ob.matrix_world; Wi = W.inverted()
		bm = bmesh.new(); bm.from_mesh(ob.data)
		bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.001)
		for isl in islands(bm):
			vs = list({v for f in isl for v in f.verts})
			P = [W @ v.co for v in vs]
			c = sum(P, Vector()) / len(P)
			radial = Vector((c.x - hx, c.y - hy, 0))
			r = radial.length
			if r < 1:
				continue
			u = radial / r                                  # out of the wall
			t = Vector((-u.y, u.x, 0))                      # along it
			for v, p in zip(vs, P):
				d = p - c
				q = Vector((hx, hy, 0)) + u * (r + .35 + (.2 if d.dot(u) > 0 else 0)) + t * d.dot(t)
				q.z = p.z
				v.co = Wi @ q
			n += 1
		bm.to_mesh(ob.data); bm.free()
	total += n
	bpy.ops.object.select_all(action='DESELECT')
	obs = [o for o in bpy.data.objects if o.type == 'MESH']
	for o in obs:
		o.select_set(True)
	bpy.context.view_layer.objects.active = obs[0]
	bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, "konoha_v2__%s.fbx" % name), use_selection=True, object_types={'MESH'},
	                         apply_scale_options='FBX_SCALE_UNITS', add_leaf_bones=False, bake_anim=False, mesh_smooth_type='FACE', path_mode='STRIP')
	print("PANES", name, n)
print("TOTAL", total)
