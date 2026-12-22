#!/usr/bin/env python3
# Konoha d'après le plan de François (plan de jeu 01, tools/blender/plan01_data.py), habillé pour l'ANIMATEUR,
# et quatre décors de combat à part, fidèles à l'œuvre.
import os, sys, json, math
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "konoha_arena_lib.py")).read())
sys.path.insert(0, "/home/claude/roblox-dev/games/ninja-duel/tools/blender")
import plan01_data as D

FIG = "Figtree,sans-serif"
BIG = "'Big Shoulders Display',sans-serif"

# ------------------------------------------------------------------ the lots: one type each, by rule
ROOFC = {"bleu": "#3F5E7A", "rouge": "#B0472F", "brun": "#7A5A44", "vert": "#4F7458"}
TYPES = {
    "T1": ("Maison à citerne", "2 étages, toit-terrasse, une citerne ronde sur pieds"),
    "T2": ("Tour ronde", "3 étages, un cylindre, toit conique, fenêtres en bande"),
    "T3": ("Maison-boutique", "étage sur boutique, auvent, rideau à l'entrée, enseigne verticale"),
    "T4": ("Maison à cour", "1 étage autour d'une cour plantée, mur bas"),
    "T5": ("Long logis", "3 étages, long et étroit, coursive à chaque étage"),
}
def in_rect(x, z, r, pad=0):
    return r[0] - pad <= x <= r[2] + pad and r[1] - pad <= z <= r[3] + pad
def lot_type(name, x, z, w, d):
    long_ = max(w, d) / min(w, d)
    near_shop = any(in_rect(x, z, D.STREETS[k], 40) for k in ("Plaza", "CrossStreet"))
    if long_ >= 2.0: return "T5"
    if near_shop and z > -40: return "T3"
    if x < -150 and z > 150 and w * d >= 4000: return "T4"
    if long_ < 1.3 and max(w, d) <= 70: return "T2"
    return "T1"
def storeys(t, x, z):
    base = {"T1": 2, "T2": 3, "T3": 2, "T4": 1, "T5": 3}[t]
    return base + (1 if math.hypot(x, z + 219) < 260 and t != "T4" else 0)   # higher near the council
LOTS = {k: (x, z, w, d, c, lot_type(k, x, z, w, d)) for k, (x, z, w, d, c) in D.LOTS.items()}

# ------------------------------------------------------------------ K1: the plan, dressed
X0, Z0, X1, Z1 = -565, -510, 565, 520
S = 1.22
def P(x, z): return ((x - X0) * S, (z - Z0) * S)
W, H = (X1 - X0) * S, (Z1 - Z0) * S
def R(x0, z0, x1, z1, fill, extra=""):
    a, b = P(x0, z0), P(x1, z1)
    return f'<rect x="{a[0]:.1f}" y="{a[1]:.1f}" width="{b[0]-a[0]:.1f}" height="{b[1]-a[1]:.1f}" fill="{fill}" {extra}/>'
def RC(cx, cz, w, d, fill, extra=""):
    return R(cx - w / 2, cz - d / 2, cx + w / 2, cz + d / 2, fill, extra)
def roof(cx, cz, w, d, col, h=8, ridge=True):
    a = P(cx - w / 2, cz - d / 2); sh = min(9, 2 + h / 3)
    o = f'<rect x="{a[0]+sh:.1f}" y="{a[1]+sh:.1f}" width="{w*S:.1f}" height="{d*S:.1f}" fill="#2A1F18" opacity=".22"/>'
    o += f'<rect x="{a[0]:.1f}" y="{a[1]:.1f}" width="{w*S:.1f}" height="{d*S:.1f}" fill="{col}" stroke="#1C1512" stroke-opacity=".55" stroke-width="1.2"/>'
    if ridge:
        if w >= d:
            y = a[1] + d * S / 2
            o += f'<rect x="{a[0]:.1f}" y="{a[1]:.1f}" width="{w*S:.1f}" height="{d*S/2:.1f}" fill="#fff" opacity=".10"/><line x1="{a[0]+2:.1f}" y1="{y:.1f}" x2="{a[0]+w*S-2:.1f}" y2="{y:.1f}" stroke="#1C1512" stroke-opacity=".45" stroke-width="1.6"/>'
        else:
            x = a[0] + w * S / 2
            o += f'<rect x="{a[0]:.1f}" y="{a[1]:.1f}" width="{w*S/2:.1f}" height="{d*S:.1f}" fill="#fff" opacity=".10"/><line x1="{x:.1f}" y1="{a[1]+2:.1f}" x2="{x:.1f}" y2="{a[1]+d*S-2:.1f}" stroke="#1C1512" stroke-opacity=".45" stroke-width="1.6"/>'
    return o
def tank(cx, cz, r, col="#C9C3B4"):
    px, pz = P(cx, cz)
    return (f'<circle cx="{px+3:.1f}" cy="{pz+3:.1f}" r="{r*S:.1f}" fill="#2A1F18" opacity=".25"/><circle cx="{px:.1f}" cy="{pz:.1f}" r="{r*S:.1f}" fill="{col}" stroke="#4A433A" stroke-width="1.5"/>'
            f'<circle cx="{px:.1f}" cy="{pz:.1f}" r="{r*S*.55:.1f}" fill="none" stroke="#7A7366" stroke-width="1.2"/>')
def tree(x, z, r=11, col="#5E7D4C"):
    px, pz = P(x, z)
    return (f'<circle cx="{px+4:.1f}" cy="{pz+4:.1f}" r="{r*S:.1f}" fill="#2A1F18" opacity=".2"/><circle cx="{px:.1f}" cy="{pz:.1f}" r="{r*S:.1f}" fill="{col}" stroke="#36502C" stroke-width="1.4"/>'
            f'<circle cx="{px-r*S*.3:.1f}" cy="{pz-r*S*.3:.1f}" r="{r*S*.45:.1f}" fill="#8AA86A" opacity=".55"/>')
def lantern(x, z):
    px, pz = P(x, z)
    return f'<circle cx="{px:.1f}" cy="{pz:.1f}" r="3.6" fill="#E9A93C" stroke="#6E4A1A" stroke-width="1"/>'
def label(t, x, z, size=15, col=INK, anchor="middle", halo="#F4ECDC"):
    px, pz = P(x, z)
    return (f'<text x="{px:.1f}" y="{pz:.1f}" text-anchor="{anchor}" font-family="{BIG}" font-weight="800" font-size="{size}" letter-spacing="1.4" '
            f'fill="{col}" stroke="{halo}" stroke-width="4" paint-order="stroke">{t}</text>')

def lot_glyph(k, x, z, w, d, c, t):
    col = ROOFC[c]; h = storeys(t, x, z) * 8
    if t == "T2":   # round tower: a disc in its lot, a small yard around
        r = min(w, d) / 2 - 3
        px, pz = P(x, z)
        o = RC(x, z, w, d, "#E2D3B4", 'stroke="#B9A684" stroke-width="1"')
        o += (f'<circle cx="{px+7:.1f}" cy="{pz+7:.1f}" r="{r*S:.1f}" fill="#2A1F18" opacity=".22"/><circle cx="{px:.1f}" cy="{pz:.1f}" r="{r*S:.1f}" fill="{col}" stroke="#1C1512" stroke-opacity=".55" stroke-width="1.2"/>'
              f'<circle cx="{px:.1f}" cy="{pz:.1f}" r="{r*S*.18:.1f}" fill="#1C1512" opacity=".35"/>'
              + "".join(f'<line x1="{px:.1f}" y1="{pz:.1f}" x2="{px+math.cos(a)*r*S:.1f}" y2="{pz+math.sin(a)*r*S:.1f}" stroke="#1C1512" stroke-opacity=".22"/>' for a in [i * math.pi / 4 for i in range(8)]))
        return o
    if t == "T4":   # courtyard house: a U of roofs round a planted court
        o = RC(x, z, w, d, "#D9C9A6", 'stroke="#8A7656" stroke-width="2"')
        b = min(w, d) * .3
        o += roof(x, z - d / 2 + b / 2, w, b, col, h) + roof(x - w / 2 + b / 2, z + b / 2, b, d - b, col, h, False) + roof(x + w / 2 - b / 2, z + b / 2, b, d - b, col, h, False)
        o += tree(x, z + b * .45, min(w, d) * .14, "#6E8F58")
        return o
    o = roof(x, z, w, d, col, h)
    if t == "T1":
        o += tank(x + w * .22, z - d * .18, min(w, d) * .17)
    if t == "T3":   # awning on the street side
        side = 1 if z < 100 else -1
        o += RC(x, z + side * (d / 2 + 2.5), w * .86, 5, "#C9A24A", 'stroke="#6E4A1A" stroke-width=".8"')
    if t == "T5":   # galleries: thin lines along the long side
        a = P(x - w / 2, z - d / 2)
        if d > w:
            o += "".join(f'<line x1="{a[0]+w*S*f:.1f}" y1="{a[1]+3:.1f}" x2="{a[0]+w*S*f:.1f}" y2="{a[1]+d*S-3:.1f}" stroke="#F2EDE4" stroke-opacity=".35" stroke-width="1"/>' for f in (.18, .82))
        else:
            o += "".join(f'<line x1="{a[0]+3:.1f}" y1="{a[1]+d*S*f:.1f}" x2="{a[0]+w*S-3:.1f}" y2="{a[1]+d*S*f:.1f}" stroke="#F2EDE4" stroke-opacity=".35" stroke-width="1"/>' for f in (.18, .82))
    return o

def plan_svg():
    o = [f'<svg viewBox="0 0 {W:.0f} {H:.0f}" width="{W:.0f}" height="{H:.0f}" role="img" aria-label="Konoha, plan habillé" style="display:block">']
    o.append('<defs><pattern id="pave" width="9" height="9" patternUnits="userSpaceOnUse"><rect width="9" height="9" fill="#EFE3C8"/><path d="M0 0H9M0 0V9" stroke="#DCCCA8" stroke-width=".8"/></pattern>'
             '<pattern id="rock" width="10" height="10" patternUnits="userSpaceOnUse" patternTransform="rotate(30)"><rect width="10" height="10" fill="#9C8A70"/><path d="M0 0V10" stroke="#7E6E56" stroke-width="2"/></pattern>'
             '<pattern id="grass" width="12" height="12" patternUnits="userSpaceOnUse"><rect width="12" height="12" fill="#CBD3A8"/><circle cx="3" cy="4" r="1" fill="#A9B682"/><circle cx="9" cy="9" r="1" fill="#A9B682"/></pattern></defs>')
    # the forest all around, then the village ground
    o.append(f'<rect width="{W:.0f}" height="{H:.0f}" fill="#6F8A5A"/>')
    import random
    rnd = random.Random(11)
    for _ in range(420):
        x, z = rnd.uniform(X0, X1), rnd.uniform(Z0, Z1)
        if in_rect(x, z, D.GROUND, 6): continue
        r = rnd.uniform(8, 16); px, pz = P(x, z)
        o.append(f'<circle cx="{px:.0f}" cy="{pz:.0f}" r="{r*S:.0f}" fill="{rnd.choice(["#5E7A4A", "#56713F", "#6A8854"])}" stroke="#3E5530" stroke-width="1"/>')
    o.append(R(*D.GROUND, "url(#grass)"))
    # the crest (north): rock bands, the champions' terrace with its four stones
    for cx, cz, w, d in D.CREST:
        o.append(RC(cx, cz, w, d, "url(#rock)", 'stroke="#5E5040" stroke-width="2"'))
    o.append(R(-565, -510, 565, -460, "url(#rock)", 'opacity=".55"'))
    for sx in D.STONES:
        px, pz = P(sx, -445)
        o.append(f'<ellipse cx="{px:.1f}" cy="{pz:.1f}" rx="{9*S:.1f}" ry="{6*S:.1f}" fill="#D8CDB8" stroke="#4A4034" stroke-width="2"/>')
    # streets and squares, paved
    for k, r in D.STREETS.items():
        o.append(R(*r, "url(#pave)"))
    # duel circles (François's six): dashed, kept empty
    for k, (x, y, z, dia, ax, half) in D.DUELS.items():
        px, pz = P(x, z)
        o.append(f'<circle cx="{px:.1f}" cy="{pz:.1f}" r="{dia/2*S:.1f}" fill="#F3E4B8" fill-opacity=".55" stroke="{SEAL}" stroke-width="2" stroke-dasharray="6 5"/>')
    # the hospital: teal roof, parapet, two tanks, the wall runs and posts
    hx, hz, hw, hd = D.HOSPITAL
    o.append(roof(hx, hz, hw, hd, "#2F6E6A", 60, False))
    o.append(RC(hx, hz, hw - 6, hd - 6, "none", 'stroke="#1E4A47" stroke-width="3"'))
    px, pz = P(hx, hz); o.append(f'<circle cx="{px:.1f}" cy="{pz:.1f}" r="{90*S:.1f}" fill="#8FA36A" fill-opacity=".6" stroke="{SEAL}" stroke-width="2" stroke-dasharray="6 5"/>')
    for (cx, cz, w, d) in D.TANKS:
        o.append(tank(cx, cz, w / 2, "#BFC7BE"))
    for (x0, z0, w, d) in D.RUN_LANES:
        o.append(RC(x0, z0, w * .5, d, "#24324A", 'stroke="#B0472F" stroke-width="2"'))
    for k, x, z in D.POSTS:
        px, pz = P(x, z); o.append(f'<rect x="{px-3:.1f}" y="{pz-3:.1f}" width="6" height="6" fill="#B0472F" stroke="#1C1512" stroke-width=".8"/>')
    # council (red, its upper floor)
    o.append(roof(*D.COUNCIL, "#B0472F", 40) + roof(*D.COUNCIL_TOP, "#C9603F", 56))
    # academy: the school (red), two dojos (blue), poles
    o.append(roof(*D.SCHOOL, "#B0472F", 32))
    for dj in D.DOJOS: o.append(roof(*dj, "#3F5E7A", 21))
    for x, z in D.POLES:
        px, pz = P(x, z); o.append(f'<circle cx="{px:.1f}" cy="{pz:.1f}" r="4" fill="#7A5A44" stroke="#1C1512"/>')
    # arena: floor, stands, towers
    ax, az, aw, ad = D.ARENA_FLOOR
    o.append(RC(ax, az, aw, ad, "#E8D3A0", 'stroke="#B39A64" stroke-width="2"'))
    for (x, z, w, d, top) in D.stands():
        o.append(RC(x, z, w, d, ["#C9A27A", "#B98D64", "#A9794F", "#98673E"][top // 4 - 1], 'stroke="#5A3E26" stroke-width=".6"'))
    for x, z in D.ARENA_TOWERS: o.append(roof(x, z, 36, 36, "#B0472F", 34))
    # the 31 houses
    for k, (x, z, w, d, c, t) in LOTS.items():
        o.append(lot_glyph(k, x, z, w, d, c, t))
    # the street dressing (rules from K1b): lanterns on the avenue, stalls along the cross street, garden cherries
    for z in range(190, 405, 24):
        o.append(lantern(-70, z) + lantern(70, z))
    for x in range(-520, 540, 36):
        if not (-110 < x < 110): o.append(RC(x, 62, 22, 9, "#C9A24A", 'stroke="#6E4A1A" stroke-width=".8"'))
    for x in range(-515, -185, 30):
        o.append(tree(x, 282, 6.5, "#D8A0A6"))
    for z in range(165, 395, 30):
        o.append(tree(-310, z, 6, "#D8A0A6"))
    for (x, z) in D.TREES:
        o.append(tree(x, z, 12))
    # gate
    for x, z in D.GATE_TOWERS: o.append(roof(x, z, 26, 28, "#7A5A44", 40, False))
    o.append(RC(*D.GATE_BEAM, "#B0472F", 'stroke="#1C1512" stroke-width="2"'))
    # labels
    for t, x, z, s, col in [("LA CRÊTE DES CHAMPIONS", 0, -486, 19, CREAM), ("HÔPITAL · TOIT +60", -320, -296, 15, CREAM), ("CONSEIL", 0, -300, 15, INK),
                            ("ACADÉMIE", 316, -340, 15, INK), ("PLACE", 0, 100, 15, INK), ("MARCHÉ", -310, 150, 14, INK), ("ARÈNE", 322, 264, 16, INK),
                            ("GRANDE RUE", 0, 330, 15, INK), ("JARDINS", -360, 286, 14, INK), ("LA PORTE", 0, 446, 16, CREAM), ("LA FORÊT", 0, 500, 18, CREAM),
                            ("RUE DU MARCHÉ", 420, 90, 12, INK)]:
        o.append(label(t, x, z, s, col, halo="#1C1512" if col == CREAM else "#F4ECDC"))
    for k, (x, z, w, d, c, t) in LOTS.items():
        px, pz = P(x, z)
        o.append(f'<text x="{px:.1f}" y="{pz+4:.1f}" text-anchor="middle" font-family="{FIG}" font-weight="800" font-size="10.5" fill="#F7F2E8" stroke="#1C1512" stroke-width="2.6" paint-order="stroke">{k[1:]}·{t}</text>')
    # scale + north
    sx, sz = P(380, 470)
    o.append(f'<rect x="{sx:.1f}" y="{sz:.1f}" width="{100*S:.1f}" height="8" fill="{CREAM}" stroke="{INK}"/><rect x="{sx:.1f}" y="{sz:.1f}" width="{50*S:.1f}" height="8" fill="{INK}"/>'
             f'<text x="{sx:.1f}" y="{sz-7:.1f}" font-family="{FIG}" font-weight="800" font-size="13" fill="{CREAM}" stroke="#1C1512" stroke-width="3" paint-order="stroke">100 studs (studs du jeu)</text>')
    nx, nz = P(530, -380)
    o.append(f'<path d="M{nx:.1f} {nz-24:.1f} L{nx+11:.1f} {nz+11:.1f} L{nx:.1f} {nz+4:.1f} L{nx-11:.1f} {nz+11:.1f} Z" fill="{INK}" stroke="{CREAM}" stroke-width="1.5"/>'
             f'<text x="{nx:.1f}" y="{nz+32:.1f}" text-anchor="middle" font-family="{BIG}" font-weight="900" font-size="19" fill="{INK}" stroke="#F4ECDC" stroke-width="3" paint-order="stroke">N</text>')
    o.append('</svg>')
    return "".join(o)

def type_icon(t, size=30):
    c = "#7A5A44"
    if t == "T1": return f'<svg width="{size}" height="{size}" viewBox="0 0 30 30"><rect x="3" y="5" width="24" height="20" fill="{c}"/><circle cx="20" cy="11" r="5" fill="#C9C3B4" stroke="#4A433A"/></svg>'
    if t == "T2": return f'<svg width="{size}" height="{size}" viewBox="0 0 30 30"><circle cx="15" cy="15" r="11" fill="{c}"/></svg>'
    if t == "T3": return f'<svg width="{size}" height="{size}" viewBox="0 0 30 30"><rect x="3" y="4" width="24" height="18" fill="{c}"/><rect x="5" y="22" width="20" height="4" fill="#C9A24A"/></svg>'
    if t == "T4": return f'<svg width="{size}" height="{size}" viewBox="0 0 30 30"><rect x="3" y="3" width="24" height="24" fill="#D9C9A6" stroke="#8A7656"/><path d="M3 3H27V10H3ZM3 3H10V27H3ZM20 3H27V27H20Z" fill="{c}"/><circle cx="15" cy="18" r="4" fill="#6E8F58"/></svg>'
    return f'<svg width="{size}" height="{size}" viewBox="0 0 30 30"><rect x="9" y="2" width="12" height="26" fill="{c}"/><path d="M11 3V27M19 3V27" stroke="#F2EDE4" stroke-opacity=".5"/></svg>'

def k1():
    pw = W
    BW, BH = int(pw) + 640, int(H) + 150
    types = "".join(f'<div style="display:flex;gap:12px;align-items:center">{type_icon(t)}<div style="display:flex;flex-direction:column;gap:2px"><span style="font:800 16px/1.2 {FIG};color:{INK}">{t} · {n}</span><span style="font:600 13px/1.35 {FIG};color:#5A4A3A">{d}</span></div></div>' for t, (n, d) in TYPES.items())
    roofs = "".join(f'<span style="display:flex;gap:6px;align-items:center"><span style="width:18px;height:18px;background:{v};border:1px solid #1C1512"></span><span style="font:700 13px/1 {FIG};color:#3A2F28">{k}</span></span>' for k, v in ROOFC.items())
    html = (HEAD % "Konoha, plan habillé").replace('lang="en"', 'lang="fr"') + (
        f'<div style="width:{BW}px;height:{BH}px;box-sizing:border-box;padding:44px 52px;background:{PAPER};font-family:{FIG};display:flex;gap:40px">'
        f'<div style="flex:none;width:{pw:.0f}px;display:flex;flex-direction:column;gap:14px">'
        f'<h1 style="margin:0;font:900 54px/0.95 {BIG};letter-spacing:1px;color:{INK}">KONOHA · LE PLAN HABILLÉ</h1>'
        f'<div style="border:3px solid {INK};box-shadow:0 10px 30px rgba(20,16,17,.18)">{plan_svg()}</div></div>'
        f'<div style="flex:1;display:flex;flex-direction:column;gap:20px;padding-top:70px">'
        f'<p style="margin:0;font:700 17px/1.5 {FIG};color:#2A221D">Ton plan de jeu 01, aux mêmes places et aux mêmes tailles, avec ce qu\'il manque pour que l\'ANIMATEUR en tire un joli village : le type de chaque maison, ses étages, et ce qu\'on pose dans chaque rue.</p>'
        f'<p style="margin:0;font:600 15px/1.5 {FIG};color:#3A2F28">Rien n\'est tiré au hasard. Chaque maison a un numéro (ton M01 à M31) et un type (T1 à T5) qui découle d\'une règle écrite sur la planche suivante. Les couleurs de toit sont les tiennes.</p>'
        f'<span style="font:800 13px/1 {FIG};letter-spacing:2px;color:#7A6A58">LES CINQ MAISONS</span>{types}'
        f'<span style="font:800 13px/1 {FIG};letter-spacing:2px;color:#7A6A58;margin-top:6px">TES COULEURS DE TOIT</span><div style="display:flex;gap:18px">{roofs}</div>'
        f'<span style="font:800 13px/1 {FIG};letter-spacing:2px;color:#7A6A58;margin-top:6px">SUR LE PLAN</span>'
        f'<div style="display:flex;flex-direction:column;gap:7px;font:600 14px/1.35 {FIG};color:#3A2F28">'
        f'<span>• <b>14·T3</b> : maison M14, type T3.</span><span>• Cercles rouges pointillés : tes six duels, gardés vides.</span>'
        f'<span>• Points ambrés : lanternes de la grande rue, une paire tous les 24 studs.</span><span>• Cases dorées : étals de la rue du marché.</span>'
        f'<span>• Ronds roses : cerisiers des jardins.</span><span>• Planches bleu nuit et poteaux rouges : les montées de l\'hôpital (DEC-066).</span></div>'
        f'</div></div>') + tail(BW, BH, pins=False)
    write("K1_Plan.dc.html", html)
    return BW, BH

# ------------------------------------------------------------------ K1b: the recipe (typologies in elevation + the lot table)
def elevation(t):
    w, h = 300, 200
    o = [f'<svg viewBox="0 0 {w} {h}" width="{w}" height="{h}" role="img" aria-label="{t}" style="display:block">', f'<rect width="{w}" height="{h}" fill="#DCE6EC"/><rect y="176" width="{w}" height="24" fill="#CDBB94"/>']
    wall, trim, roofc, win = "#EBDDBF", "#7A5A44", "#B0472F", "#3E3A36"
    def windows(x0, y0, n, m, ww=18, hh=14, gx=12, gy=14):
        return "".join(f'<rect x="{x0+i*(ww+gx)}" y="{y0+j*(hh+gy)}" width="{ww}" height="{hh}" fill="{win}" stroke="{trim}" stroke-width="2"/>' for i in range(n) for j in range(m))
    if t == "T1":
        o.append(f'<rect x="60" y="76" width="180" height="100" fill="{wall}" stroke="{trim}" stroke-width="3"/><rect x="54" y="70" width="192" height="8" fill="{trim}"/>' + windows(80, 92, 5, 2) +
                 f'<rect x="132" y="146" width="36" height="30" fill="{trim}"/><rect x="170" y="40" width="52" height="30" rx="6" fill="#C9C3B4" stroke="#4A433A" stroke-width="2"/><path d="M176 70V78M216 70V78" stroke="#4A433A" stroke-width="3"/><path d="M60 110H40V176" stroke="#555" stroke-width="2" fill="none"/>')
    elif t == "T2":
        o.append(f'<rect x="95" y="56" width="110" height="120" fill="{wall}" stroke="{trim}" stroke-width="3"/><path d="M85 58 L150 22 L215 58 Z" fill="{roofc}" stroke="{trim}" stroke-width="2"/>'
                 f'<path d="M95 90H205M95 128H205" stroke="{trim}" stroke-width="2"/><rect x="100" y="70" width="100" height="12" fill="{win}"/><rect x="100" y="104" width="100" height="12" fill="{win}"/><rect x="100" y="140" width="100" height="12" fill="{win}"/>'
                 f'<path d="M95 56Q150 70 205 56" fill="none" stroke="#000" stroke-opacity=".15" stroke-width="6"/>')
    elif t == "T3":
        o.append(f'<rect x="50" y="70" width="200" height="106" fill="{wall}" stroke="{trim}" stroke-width="3"/><path d="M40 72 L150 40 L260 72 Z" fill="#3F5E7A" stroke="{trim}" stroke-width="2"/>' + windows(70, 84, 6, 1, 18, 16, 10) +
                 f'<path d="M44 122 L256 122 L248 134 L52 134 Z" fill="#C9A24A" stroke="#6E4A1A" stroke-width="2"/><rect x="70" y="136" width="160" height="40" fill="#5A4636"/>'
                 + "".join(f'<rect x="{x}" y="136" width="24" height="22" fill="#2F4A7A"/>' for x in (100, 128, 156, 184)) + f'<rect x="232" y="78" width="12" height="40" fill="{SEAL}"/><circle cx="58" cy="146" r="7" fill="#E9A93C"/>')
    elif t == "T4":
        o.append(f'<rect x="30" y="140" width="240" height="36" fill="#D9C9A6" stroke="#8A7656" stroke-width="3"/><rect x="60" y="96" width="180" height="50" fill="{wall}" stroke="{trim}" stroke-width="3"/><path d="M44 100 L150 66 L256 100 Z" fill="#4F7458" stroke="{trim}" stroke-width="2"/>'
                 + windows(76, 110, 5, 1, 20, 14, 14) + f'<ellipse cx="246" cy="112" rx="28" ry="22" fill="#D8A0A6"/><rect x="243" y="122" width="6" height="22" fill="#6E5236"/>')
    else:
        o.append(f'<rect x="40" y="40" width="220" height="136" fill="{wall}" stroke="{trim}" stroke-width="3"/><path d="M32 42 L150 18 L268 42 Z" fill="#7A5A44" stroke="{trim}" stroke-width="2"/>'
                 + "".join(f'<rect x="36" y="{y}" width="228" height="5" fill="{trim}"/>' for y in (84, 128)) + windows(56, 52, 7, 3, 16, 14, 13, 30) + '<path d="M260 50 L288 30" stroke="#555" stroke-width="2"/>')
    o.append('</svg>')
    return "".join(o)

def k1b():
    BW, BH = 1920, 900
    cards = []
    for t, (n, d) in TYPES.items():
        lots = [k for k, v in LOTS.items() if v[5] == t]
        rule = {"T1": "Le cas général : au nord de la rue transversale, autour du conseil.",
                "T2": "Lot presque carré, 66 studs au plus.",
                "T3": "Lot qui touche la place ou la rue transversale, côté sud.",
                "T4": "Grand lot au sud-ouest, côté jardins.",
                "T5": "Lot deux fois plus long que large."}[t]
        cards.append(f'<div style="background:#fff;border:2px solid #E2D6C2;border-radius:14px;padding:16px;display:flex;flex-direction:column;gap:10px;width:332px;box-sizing:border-box">'
                     f'{elevation(t)}<span style="font:900 26px/1 {BIG};color:{INK};letter-spacing:1px">{t} · {n.upper()}</span>'
                     f'<span style="font:600 14px/1.4 {FIG};color:#3A2F28">{d}.</span>'
                     f'<span style="font:700 13px/1.4 {FIG};color:{SEAL}">Règle : {rule}</span>'
                     f'<span style="font:700 13px/1.45 {FIG};color:#5A4A3A">{len(lots)} maisons : {", ".join(lots)}</span></div>')
    streets = [("Grande rue (de la porte à la place)", "Lanternes ambrées par paires tous les 24 studs, bannières rouges en travers tous les 48, façades T3 et T5 à hauteur variée (16 à 32 studs)."),
               ("Rue transversale", "Étals à auvent doré côté nord, fils tendus entre des poteaux de bois, enseignes verticales rouges. Trois passages libres face aux rues qui descendent."),
               ("Place", "Sol dallé plus clair, un arbre à chaque coin, le cercle de duel vide au centre ; bancs et pots en bordure seulement."),
               ("Jardins (sud-ouest)", "Allées bordées de cerisiers tous les 30 studs, murs bas des maisons à cour, lanternes de pierre aux croisements."),
               ("Cour de l'hôpital", "Pins taillés, la double montée bleu nuit et rouge, rien qui gêne la course vers le toit."),
               ("Route du nord", "Pied de la crête : rochers, cascade fine, les quatre pierres des champions au-dessus.")]
    st = "".join(f'<div style="display:flex;flex-direction:column;gap:4px"><span style="font:800 15px/1.2 {FIG};color:{INK}">{a}</span><span style="font:600 14px/1.45 {FIG};color:#3A2F28">{b}</span></div>' for a, b in streets)
    rules = ["Chaque maison a son numéro, son type, son nombre d'étages, sa couleur de toit : le générateur lit ce tableau, il ne tire rien au sort.",
             "Plus on est près du conseil, plus on monte : un étage de plus dans un rayon de 260 studs.",
             "La façade d'une maison regarde la rue la plus proche ; l'entrée et l'enseigne sont de ce côté.",
             "Les variations viennent d'une liste fixe par type (balcon, citerne, enseigne, auvent) et de la lettre du lot, pas du hasard.",
             "De la porte, on voit le conseil et la crête : rien de plus haut que 32 studs sur l'axe de la grande rue.",
             "Le style suit l'œuvre : enduits crème et ocre, citernes rondes sur les toits, tours rondes, fils et enseignes verticales. Ni feuille, ni spirale, ni kanji."]
    ru = "".join(f'<li style="margin:0 0 8px">{x}</li>' for x in rules)
    html = (HEAD % "Konoha, la recette").replace('lang="en"', 'lang="fr"') + (
        f'<div style="width:{BW}px;height:{BH}px;box-sizing:border-box;padding:44px 52px;background:{PAPER};font-family:{FIG};display:flex;flex-direction:column;gap:22px">'
        f'<div style="display:flex;align-items:baseline;gap:22px"><h1 style="margin:0;font:900 54px/0.95 {BIG};color:{INK}">LA RECETTE DU VILLAGE</h1>'
        f'<span style="font:700 18px/1.3 {FIG};color:#5A4A3A">Pour l\'ANIMATEUR : de ton plan à un village qui a l\'air pensé, maison par maison.</span></div>'
        f'<div style="display:flex;gap:14px">{"".join(cards)}</div>'
        f'<div style="display:flex;gap:40px">'
        f'<section style="flex:1"><h2 style="margin:0 0 12px;font:900 26px/1 {BIG};letter-spacing:2px;color:{INK}">PAS AU HASARD : SIX RÈGLES</h2><ul style="margin:0;padding-left:20px;font:600 15px/1.45 {FIG};color:#2A221D">{ru}</ul></section>'
        f'<section style="flex:1.15;display:grid;grid-template-columns:1fr 1fr;gap:14px 26px"><h2 style="grid-column:1/-1;margin:0;font:900 26px/1 {BIG};letter-spacing:2px;color:{INK}">CE QU\'ON POSE DANS CHAQUE RUE</h2>{st}</section>'
        f'</div></div>') + tail(BW, BH, pins=False)
    write("K1b_Recette.dc.html", html)
    return BW, BH

# ------------------------------------------------------------------ the four arenas: places of their own, faithful to the work
def arena_board(fname, title, hook, plan, cut, work, added, rules, size, palette, pieces):
    BW, BH = 1920, 1120
    li = lambda xs, gap=8: "".join(f'<li style="margin:0 0 {gap}px">{x}</li>' for x in xs)
    pal = "".join(f'<span style="display:flex;flex-direction:column;gap:6px;align-items:center"><span style="width:46px;height:46px;border-radius:50%;background:{c};border:2px solid rgba(20,16,17,.15)"></span><span style="font:700 11px/1.2 {FIG};color:#5A4A3A;text-align:center;width:64px">{n}</span></span>' for c, n in palette)
    sec = lambda t, body, f="500 15px/1.45": f'<section><h2 style="margin:0 0 8px;font:900 24px/1 {BIG};letter-spacing:2px;color:{INK}">{t}</h2><ul style="margin:0;padding-left:20px;font:{f} {FIG};color:#2A221D">{body}</ul></section>'
    html = (HEAD % title).replace('lang="en"', 'lang="fr"') + (
        f'<div style="width:{BW}px;height:{BH}px;box-sizing:border-box;padding:44px 52px;background:{PAPER};font-family:{FIG};display:flex;flex-direction:column;gap:20px">'
        f'<div style="display:flex;align-items:baseline;gap:22px"><h1 style="margin:0;font:900 54px/0.95 {BIG};letter-spacing:1px;color:{INK}">{title}</h1>'
        f'<span style="font:700 18px/1.3 {FIG};color:#5A4A3A">{hook}</span></div>'
        f'<div style="display:flex;gap:34px">'
        f'<div style="flex:none;display:flex;flex-direction:column;gap:12px"><span style="font:800 13px/1 {FIG};letter-spacing:2px;color:#7A6A58">VU DU DESSUS · {size}</span>'
        f'<div style="background:#EDE4D2;border:3px solid {INK}">{plan}</div>'
        f'<span style="font:800 13px/1 {FIG};letter-spacing:2px;color:#7A6A58;margin-top:6px">EN COUPE · LES HAUTEURS</span>'
        f'<div style="background:#E4DACB;border:3px solid {INK}">{cut}</div>'
        f'<div style="display:flex;gap:10px;margin-top:6px">{pal}</div></div>'
        f'<div style="flex:1;display:flex;flex-direction:column;gap:16px">'
        + sec("FIDÈLE À L'ŒUVRE", li([f"<b>{a}</b> — {b}" for a, b in work]))
        + sec("CE QU'ON AJOUTE POUR LE DUEL", li(added), "600 15px/1.45")
        + sec("LE DUEL D'ICI", li(rules), "600 15px/1.45")
        + sec("POUR L'ANIMATEUR · LES PIÈCES", li(pieces, 4), "600 14px/1.4")
        + f'</div></div></div>') + tail(BW, BH, pins=False)
    write(fname, html)

def arenas():
    p, c = hospital()
    p = p.replace("#B87333", "#BFC7BE").replace("#6E4420", "#5E655C").replace("#8C5A2A", "#7E867C")
    c = c.replace("#B87333", "#BFC7BE").replace("RUE · 24 STUDS PLUS BAS", "LA RUE · 60 STUDS PLUS BAS").replace(">6 STUDS<", ">CITERNE · 16 STUDS<")
    arena_board("K2_Hopital.dc.html", "A · LE TOIT DE L'HÔPITAL", "Un décor à part : le toit où deux rivaux se sont battus.", p, c,
        [("Naruto, épisode 107", "le duel de Naruto et Sasuke sur le toit de l'hôpital : un toit plat dallé, un garde-corps, la cabane d'escalier, deux grandes citernes d'eau sur pieds, le linge qui sèche."),
         ("La fin du duel", "les deux attaques déviées finissent dans les citernes ; les trous dans le métal disent qui a frappé le plus fort. On garde les citernes pâles et la trace qui reste.")],
        ["La verrière au milieu : un sol qui cède et une chute dans la salle en dessous.", "Une citerne crevée laisse une flaque qui fait déraper.", "Les draps qui cachent et se déchirent au coup."],
        ["Départs à 40 studs l'un de l'autre, le linge entre les deux.", "Un coup lourd sur la verrière : les deux tombent dans la salle et le duel continue.",
         "Projeté par-dessus le garde-corps : on retombe dans la rue, 60 studs plus bas, sans perdre."],
        "160 × 104 studs, à 60 au-dessus de la rue",
        [("#D8D2C6", "Dalles"), ("#BFC7BE", "Citernes"), ("#F7F4EC", "Draps"), ("#A9C4CF", "Verrière"), ("#6A6258", "Garde-corps"), ("#2F6E6A", "Façade")],
        ["Dalles en 4 variantes, garde-corps en modules de 8 studs, une cabane d'escalier.", "Deux citernes de 16 studs sur pieds, intactes et crevées.", "Verrière en 4 panneaux, entière et brisée ; la salle du dessous.", "Fils et draps (le drap qui claque, le drap déchiré)."])

    p, c = academy()
    p = p.replace("LE LONG TOIT D'ARDOISE · ON Y MONTE", "LE BÂTIMENT DE L'ACADÉMIE · ON Y MONTE").replace(">POTEAUX<", ">LES TROIS RONDINS<").replace("#4E6378", "#B0472F").replace("#2E3B48", "#6E2A1C")
    c = c.replace("#4E6378", "#B0472F").replace("#2E3B48", "#6E2A1C")
    arena_board("K3_Academie.dc.html", "B · L'ACADÉMIE ET SA COUR", "Un décor à part : la cour où tout commence.", p, c,
        [("Naruto, épisode 1", "l'académie aux murs crème et aux toits rouge brique, sa cour en terre battue, et devant l'entrée l'arbre à la balançoire où le garçon reste seul le jour du diplôme."),
         ("Naruto, épisodes 4 et 5", "le terrain d'entraînement : trois rondins plantés, l'herbe, la rivière proche, et les clochettes que le maître fait sonner.")],
        ["La cloche dans la cour : la frapper lance le défi.", "Un mur de cibles en planches qui cassent sous les projectiles.", "Le bac à sable où l'on glisse à l'atterrissage."],
        ["Départs à 36 studs, de part et d'autre des trois rondins.", "La cime de l'arbre et le toit de l'académie : deux hauteurs où se percher.",
         "Les rondins couvrent bas et se fendent au coup lourd."],
        "180 × 120 studs",
        [("#B0472F", "Toits"), ("#EBDDBF", "Murs"), ("#C9A24A", "Cloche"), ("#E3D6BC", "Cour"), ("#5F7A4E", "Arbre"), ("#8A6E54", "Rondins")],
        ["Le bâtiment : façade crème, toits rouge brique, entrée couverte.", "L'arbre à balançoire (planche et cordes).", "Trois rondins, entiers et fendus ; la cloche sur son poteau.", "Mur de cibles en planches, entier et troué."])

    p, c = street()
    p = p.replace("LA GRANDE RUE · 28 STUDS", "LA GRANDE RUE · 40 STUDS")
    arena_board("K4_GrandeRue.dc.html", "C · LA GRANDE RUE", "Un décor à part : la rue vivante du village, où le duel tombe au milieu des gens.", p, c,
        [("Naruto, épisode 1", "la poursuite dans la rue principale : maisons à étage aux enduits crème et ocre, citernes rondes sur les toits, fils tendus, enseignes verticales, le comptoir de nouilles et son rideau."),
         ("Naruto, épisodes 80 et 81", "deux étrangers en manteau au milieu des passants, le salon de thé, la tension d'un duel qui commence en pleine rue.")],
        ["Des charrettes et des tonneaux : couverts bas qui volent en éclats.", "Les bannières en travers qui se déchirent au passage.", "Un mur de façade qui cède : on traverse une maison jusqu'à la ruelle."],
        ["Les passants s'écartent au début du duel ; départs à 40 studs dans l'axe de la rue.", "Les balcons à 9 studs portent la course au mur d'une façade à l'autre.",
         "Le comptoir de nouilles reste debout : c'est le repère du lieu."],
        "40 × 95 studs (un tronçon qui se répète)",
        [("#EBDDBF", "Enduit"), ("#D99A4E", "Ocre"), ("#2F4A7A", "Rideaux"), ("#B5543C", "Bannières"), ("#E3A64A", "Lanternes"), ("#BFC7BE", "Citernes")],
        ["Façades T3 et T5 de la recette, avec balcons et enseignes.", "Le comptoir de nouilles (rideau, tabourets, lanterne).", "Charrette, tonneaux, bannière : entiers et cassés.", "Un mur de façade qui s'ouvre."])

    p, c = forest()
    arena_board("K5_Foret.dc.html", "D · LA FORÊT DES GÉANTS", "Un décor à part : le duel en hauteur, d'une branche à l'autre.", p, c,
        [("Naruto, épisodes 27 à 34", "la forêt de l'examen : des arbres immenses qui rendent les ninjas minuscules, des branches larges où l'on court, des racines énormes, la pénombre sous les cimes."),
         ("Naruto, épisodes 4 et 5", "la clairière, la rivière et ses pierres, l'herbe haute où l'on se cache.")],
        ["Trois hauteurs de branches régulières : 9, 19 et 30 studs.", "Un tronc couché sur le ruisseau qui casse au coup lourd.", "Des arches de racines qui coupent la vue."],
        ["Départs à 44 studs, de part et d'autre du ruisseau.", "Le bond ciblé passe de branche en branche ; tomber dans le ruisseau ralentit.",
         "On se cache sous une arche de racines et on en surgit."],
        "190 × 130 studs",
        [("#4A3828", "Écorce"), ("#6E5236", "Branches"), ("#A6C27E", "Cimes"), ("#7E9466", "Sous-bois"), ("#7FA3B8", "Ruisseau"), ("#9A9488", "Pierres")],
        ["Deux géants (tronc, trois étages de branches plates).", "Arches de racines, tronc couché entier et cassé.", "Ruisseau et pierres d'appui, sous-bois en touffes.", "Cimes vues d'en bas (la pénombre)."])

BW1, BH1 = k1()
BW2, BH2 = k1b()
arenas()
cj = os.path.join(ROOT, "canvas.json")
c = json.load(open(cj))
for p in c["pages"]:
    if p["id"] == "plan": p["name"] = "4 · Konoha : le plan habillé et 4 décors de combat"
c["boards"]["K1_Plan.dc.html"] = {"x": 0, "y": 0, "w": BW1, "h": BH1, "title": "Konoha · le plan habillé", "page": "plan"}
c["boards"]["K1b_Recette.dc.html"] = {"x": 0, "y": BH1 + 100, "w": BW2, "h": BH2, "title": "Konoha · la recette", "page": "plan"}
for i, n in enumerate(["K2_Hopital", "K3_Academie", "K4_GrandeRue", "K5_Foret"]):
    c["boards"][n + ".dc.html"] = {"x": BW1 + 120 + (i % 2) * 2000, "y": (i // 2) * 1200, "w": 1920, "h": 1120, "title": ["A · le toit de l'hôpital", "B · l'académie", "C · la grande rue", "D · la forêt des géants"][i], "page": "plan"}
if "K1b_Recette.dc.html" not in c["order"]:
    c["order"].insert(c["order"].index("K1_Plan.dc.html") + 1, "K1b_Recette.dc.html")
c["notes"]["t4"]["text"] = "Konoha : ton plan habillé pour l'ANIMATEUR, et quatre décors de combat à part"
json.dump(c, open(cj, "w"), ensure_ascii=False)
print("plan", BW1, BH1, {t: sum(1 for v in LOTS.values() if v[5] == t) for t in TYPES})
