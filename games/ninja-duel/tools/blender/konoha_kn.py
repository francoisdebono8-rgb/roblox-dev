# (23/12, 01 h 38) François's material kit (assets/konoha_kit/: 13 textures ALB/NOR/RGH 1024², his
# palette couleurs.json, his test street): from now on every surface of our Konoha is one of HIS
# materials. Our meshes have no UVs, so each is box-projected in object space at a size in studs
# that keeps the texture's scale (a roof tile, a plank, a paving stone) right next to a 5-stud body.
#   kn("tuile_orange", 7)            his tile, one texture every 7 studs
#   kn("enduit_creme", 14, tint=c)   his cream plaster nudged toward a colour (multiply, mild)
#   use_kit(module, ...)             rebinds the avenue/world M_* material functions onto the kit
import bpy, os, colorsys
KIT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "konoha_kit")
_M = {}


def lin(c):
	return tuple(((v / 255) / 12.92 if v / 255 <= .04045 else ((v / 255 + .055) / 1.055) ** 2.4) for v in c)


def hexc(h):
	h = h.lstrip("#")
	return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def _img(name, data):
	p = os.path.abspath(os.path.join(KIT, name + ".png"))
	im = bpy.data.images.load(p, check_existing=True)
	if data:
		im.colorspace_settings.name = "Non-Color"
	return im


def kn(name, size=12.0, tint=None, tint_k=1.0, rough_add=0.0, metal=0.0):
	key = (name, size, tint, tint_k, rough_add)
	if key in _M:
		return _M[key]
	m = bpy.data.materials.new("KN_" + name)
	m.use_nodes = True
	nt = m.node_tree
	for n in list(nt.nodes):
		nt.nodes.remove(n)
	out = nt.nodes.new("ShaderNodeOutputMaterial")
	b = nt.nodes.new("ShaderNodeBsdfPrincipled")
	b.inputs["Metallic"].default_value = metal
	# object space (box projection blends by the object's own normals; world position smeared the
	# texture into stripes on rotated buildings). Shapes bake their size into the mesh, not .scale.
	geo = nt.nodes.new("ShaderNodeTexCoord")
	mp = nt.nodes.new("ShaderNodeMapping")
	mp.inputs["Scale"].default_value = (1 / size, 1 / size, 1 / size)
	nt.links.new(geo.outputs["Object"], mp.inputs["Vector"])

	def tex(suf, data):
		t = nt.nodes.new("ShaderNodeTexImage")
		t.image = _img(name + suf, data)
		t.projection = 'BOX'; t.projection_blend = .25
		nt.links.new(mp.outputs["Vector"], t.inputs["Vector"])
		return t
	alb = tex("_ALB", False)
	col = alb.outputs["Color"]
	if tint:
		mix = nt.nodes.new("ShaderNodeMix"); mix.data_type = 'RGBA'; mix.blend_type = 'MULTIPLY'
		mix.inputs["Factor"].default_value = tint_k
		nt.links.new(col, mix.inputs["A"]); mix.inputs["B"].default_value = (*lin(tint), 1)
		col = mix.outputs["Result"]
	# a little ambient-occlusion grime in the corners, as everything in the work has
	ao = nt.nodes.new("ShaderNodeAmbientOcclusion"); ao.inputs["Distance"].default_value = 2.0
	aor = nt.nodes.new("ShaderNodeMapRange"); aor.inputs["To Min"].default_value = .62
	nt.links.new(ao.outputs["AO"], aor.inputs["Value"])
	mul = nt.nodes.new("ShaderNodeMix"); mul.data_type = 'RGBA'; mul.blend_type = 'MULTIPLY'; mul.inputs["Factor"].default_value = 1
	nt.links.new(col, mul.inputs["A"]); nt.links.new(aor.outputs["Result"], mul.inputs["B"])
	nt.links.new(mul.outputs["Result"], b.inputs["Base Color"])
	rg = tex("_RGH", True)
	if rough_add:
		ad = nt.nodes.new("ShaderNodeMath"); ad.operation = 'ADD'; ad.inputs[1].default_value = rough_add; ad.use_clamp = True
		nt.links.new(rg.outputs["Color"], ad.inputs[0]); nt.links.new(ad.outputs[0], b.inputs["Roughness"])
	else:
		nt.links.new(rg.outputs["Color"], b.inputs["Roughness"])
	nm = nt.nodes.new("ShaderNodeNormalMap")
	nt.links.new(tex("_NOR", True).outputs["Color"], nm.inputs["Color"]); nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
	nt.links.new(b.outputs[0], out.inputs["Surface"])
	_M[key] = m
	return m


def flat(c, rough=.5, metal=0.0, name="uni"):
	key = ("flat", c, rough, metal)
	if key in _M:
		return _M[key]
	m = bpy.data.materials.new("KN_" + name)
	m.use_nodes = True
	b = m.node_tree.nodes.get("Principled BSDF")
	b.inputs["Base Color"].default_value = (*lin(c), 1); b.inputs["Roughness"].default_value = rough; b.inputs["Metallic"].default_value = metal
	_M[key] = m
	return m


def _hsv(c):
	return colorsys.rgb_to_hsv(*(v / 255 for v in c))


# his palette, the base swatches
CREME, ROUGE = hexc("#D3BE90"), hexc("#954748")
LAQUE = hexc("#8A3E2A")


def plaster(c):
	h, s, v = _hsv(c)
	if (h < .06 or h > .92) and s > .3:
		return kn("enduit_rouge", 16)
	if s < .12:
		return kn("enduit_creme", 16)
	# the cream nudged toward the colour asked: still his plaster, a family of warm tints
	t = tuple(int(255 - (255 - x) * .45) for x in c)
	return kn("enduit_creme", 16, tint=t)


def wood(c=None):
	if c and sum(c) > 330:
		return kn("bois_sombre", 10, tint=(255, 236, 210), tint_k=0)   # the light wood: his dark wood, untinted
	return kn("bois_sombre", 10)


def sheet(c):
	h, s, v = _hsv(c)
	if s < .2:
		return kn("toit_planches", 9)
	if .45 < h < .7:
		return kn("tole_bleue", 8)
	if .38 < h <= .45 or (.25 < h <= .38):
		return kn("tole_turquoise", 8)
	if h < .1 or h > .9:
		return kn("tuile_orange", 7)
	return kn("tuile_ocre", 7)


def tile(c=(96, 98, 104)):
	h, s, v = _hsv(c)
	if s < .25:
		return kn("tuile_ocre", 7)
	return kn("tuile_orange", 7) if (h < .07 or h > .9) else kn("tuile_ocre", 7)


def stone(c=(150, 144, 132)):
	h, s, v = _hsv(c)
	return kn("roche_falaise", 30) if s > .2 else kn("dallage", 10)


def use_kit(*mods):
	"""Point the avenue's and the world's material functions at the kit."""
	repl = {
		"M_plaster": plaster,
		"M_wood": lambda c=None: wood(c),
		"M_roof": sheet,
		"M_tile": tile,
		"M_stone": stone,
		"M_ground": lambda: kn("terre_battue", 24),
		"M_leaf": lambda c=None: kn("feuillage", 9),
		"M_grass": lambda: kn("herbe", 12),
		"M_sand": lambda: kn("terre_battue", 24),
		"M_gravel": lambda: kn("dallage", 10),
		"M_metal": lambda c=(150, 150, 146): flat(c, .45, .5, "acier"),
		"M_cloth": lambda c: flat(c, .9, 0, "tissu"),
		"M_lacquer": lambda c: flat(c, .4, 0, "laque"),
	}
	for m in mods:
		for k, f in repl.items():
			if hasattr(m, k):
				setattr(m, k, f)
