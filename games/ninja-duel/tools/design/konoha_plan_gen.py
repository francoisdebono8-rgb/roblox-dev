#!/usr/bin/env python3
# Konoha en plan 2D (depuis Shared/KonohaLayout, le vrai plan du jeu) et quatre décors de combat.
import os, re, math, random
src = open("/home/claude/gardrobe/gen.py").read().split("# ------------------------------------------------------------------ the figure")[0]
g = {}
exec(src, g)
HEAD, tail, ROOT = g["HEAD"], g["tail"], g["ROOT"]
def write(name, html):
    open(os.path.join(ROOT, name), "w").write(html); print("wrote", name, len(html))
INK, CREAM, CK, GOLD, SEAL, PAPER = "#141011", "#F2EDE4", "#6FE3C1", "#E3B566", "#C3121D", "#F4EFE6"
L = open("/home/claude/roblox-dev/games/ninja-duel/src/Shared/KonohaLayout.luau").read()

def block(name):
    i = L.index("M.%s={" % name); j = L.index("\n}", i); return L[i:j]
num = r"(-?[\d.]+)"
districts = re.findall(r'\{id="(\w+)",name="([^"]*)",x0=%s,z0=%s,x1=%s,z1=%s' % (num, num, num, num), block("Districts"))
streets = re.findall(r'\{id="(\w+)",name="([^"]*)",a=Vector2\.new\(%s,%s\),b=Vector2\.new\(%s,%s\),width=%s' % (num, num, num, num, num), block("Streets"))
buildings = re.findall(r'\{"(\w+)",%s,%s,%s,%s,%s,%s,"(\w*)",(?:"(\w+)"|nil)\}' % (num, num, num, num, num, num), block("Buildings"))
walls = re.findall(r'\{"(\w+)",%s,%s,%s,%s,%s\}' % (num, num, num, num, num), block("Walls"))
opens = block("Open")
print(len(districts), len(streets), len(buildings), len(walls))

# ------------------------------------------------------------------ the plan
X0, X1, Z0, Z1 = -420, 420, -300, 372
S = 1.62
def P(x, z): return ((x - X0) * S, (z - Z0) * S)
W, H = (X1 - X0) * S, (Z1 - Z0) * S
TINT = {"Rock": "#B8A58C", "Civic": "#E4D3B6", "Hyuga": "#E3DDCB", "Uchiha": "#D9C1B4", "Training": "#C9D3AE", "Centre": "#E8DCC2",
        "Alleys": "#DDCDB4", "Residences": "#E6D8BE", "TeaStreet": "#E8D4B4", "Main": "#ECDDBF", "Market": "#E8D0AE"}
ROOF = {"small_house": "#8E7A68", "machiya": "#6E5A4A", "tank_house": "#B08A52", "shop_house": "#7A5E48", "apartment": "#857565",
        "clan_house": "#5E6A60", "tower_house": "#9A7A56"}
SITES = {"A": ("hospital", -66, -160), "B": ("academy", 66, -160), "C": ("street", 0, 140), "D": ("forest", 0, 300)}

def plan_svg():
    o = [f'<svg viewBox="0 0 {W:.0f} {H:.0f}" width="{W:.0f}" height="{H:.0f}" role="img" aria-label="Konoha, plan" style="display:block">']
    o.append('<defs><pattern id="hatch" width="7" height="7" patternUnits="userSpaceOnUse" patternTransform="rotate(35)"><path d="M0 0 V7" stroke="#7A6A55" stroke-width="1.2" opacity=".5"/></pattern>'
             '<filter id="soft"><feGaussianBlur stdDeviation="1.2"/></filter></defs>')
    o.append(f'<rect width="{W:.0f}" height="{H:.0f}" fill="#EDE4D2"/>')
    # outside: forests (west: the forest of death; south: the forest beyond the gate), the river west
    rnd = random.Random(7)
    def trees(x0, z0, x1, z1, n, tone):
        for _ in range(n):
            x, z = rnd.uniform(x0, x1), rnd.uniform(z0, z1)
            r = rnd.uniform(6, 13)
            px, pz = P(x, z)
            o.append(f'<circle cx="{px:.1f}" cy="{pz:.1f}" r="{r*S*.9:.1f}" fill="{tone}" opacity="{rnd.uniform(.55,.9):.2f}"/>')
    trees(-420, -300, -300, 372, 120, "#6F8A5A")
    trees(300, -300, 420, 372, 70, "#7D9466")
    trees(-300, 226, 300, 372, 150, "#6F8A5A")
    # the giant trees of the way in (big crowns)
    for (x, z) in ((-60, 270), (70, 300), (-130, 330), (140, 262), (10, 345)):
        px, pz = P(x, z)
        o.append(f'<circle cx="{px:.1f}" cy="{pz:.1f}" r="{24*S:.1f}" fill="#4F6B45"/><circle cx="{px:.1f}" cy="{pz:.1f}" r="{24*S:.1f}" fill="none" stroke="#2F4229" stroke-width="2"/>'
                 f'<circle cx="{px:.1f}" cy="{pz:.1f}" r="{5*S:.1f}" fill="#4A3828"/>')
    # river (west edge, wave 2: the baths)
    rv = " ".join(f"{P(x,z)[0]:.1f},{P(x,z)[1]:.1f}" for x, z in ((-340, -300), (-326, -180), (-348, -60), (-322, 60), (-344, 180), (-318, 290), (-336, 372)))
    o.append(f'<polyline points="{rv}" fill="none" stroke="#7FA3B8" stroke-width="{16*S:.0f}" stroke-linejoin="round" opacity=".85"/>')
    # the forest of death fence (west, far)
    fx, fz = P(-410, -150); fx2, fz2 = P(-356, 40)
    # the village ground
    gx, gz = P(-291, -262); gx2, gz2 = P(291, 217)
    o.append(f'<rect x="{gx:.1f}" y="{gz:.1f}" width="{gx2-gx:.1f}" height="{gz2-gz:.1f}" fill="#E9DDC6"/>')
    # districts
    for did, name, x0, z0, x1, z1 in districts:
        a, b = P(float(x0), float(z0)), P(float(x1), float(z1))
        fill = TINT.get(did, "#E6D8BE")
        if did == "Rock":
            o.append(f'<rect x="{a[0]:.1f}" y="{a[1]:.1f}" width="{b[0]-a[0]:.1f}" height="{b[1]-a[1]:.1f}" fill="#A89478"/><rect x="{a[0]:.1f}" y="{a[1]:.1f}" width="{b[0]-a[0]:.1f}" height="{b[1]-a[1]:.1f}" fill="url(#hatch)"/>')
        else:
            o.append(f'<rect x="{a[0]:.1f}" y="{a[1]:.1f}" width="{b[0]-a[0]:.1f}" height="{b[1]-a[1]:.1f}" fill="{fill}"/>')
    # the champions' faces on the cliff
    for i, x in enumerate((-150, -75, 0, 75, 150)):
        px, pz = P(x, -232)
        o.append(f'<circle cx="{px:.1f}" cy="{pz:.1f}" r="{17*S:.1f}" fill="#C9B79A" stroke="#6A5A46" stroke-width="2"/>'
                 + (f'<circle cx="{px:.1f}" cy="{pz:.1f}" r="{17*S:.1f}" fill="none" stroke="#6A5A46" stroke-width="2" stroke-dasharray="4 4"/>' if i else ""))
    # streets
    for sid, name, ax, az, bx, bz, w in streets:
        a, b = P(float(ax), float(az)), P(float(bx), float(bz))
        o.append(f'<line x1="{a[0]:.1f}" y1="{a[1]:.1f}" x2="{b[0]:.1f}" y2="{b[1]:.1f}" stroke="#F6EEDC" stroke-width="{float(w)*S:.1f}" stroke-linecap="round"/>')
    # open places (circles and rects)
    for m in re.finditer(r'shape="circle",at=Vector2\.new\(%s,%s\),radius=%s' % (num, num, num), opens):
        x, z, r = map(float, m.groups()); px, pz = P(x, z)
        o.append(f'<circle cx="{px:.1f}" cy="{pz:.1f}" r="{r*S:.1f}" fill="#F3E9D3"/>')
    for m in re.finditer(r'shape="rect",x0=%s,z0=%s,x1=%s,z1=%s' % (num, num, num, num), opens):
        x0, z0, x1, z1 = map(float, m.groups()); a, b = P(x0, z0), P(x1, z1)
        o.append(f'<rect x="{a[0]:.1f}" y="{a[1]:.1f}" width="{b[0]-a[0]:.1f}" height="{b[1]-a[1]:.1f}" fill="#F3E9D3"/>')
    # buildings: roofs seen from above, a shade on the south-east
    for model, x, z, w, d, h, yaw, dist, lid in buildings:
        x, z, w, d, h, yaw = map(float, (x, z, w, d, h, yaw))
        if model in ("tree",):
            continue
        if yaw in (90, 270): w, d = d, w
        a = P(x - w / 2, z - d / 2)
        base = ROOF.get(model, "#7E6A58")
        if lid: base = {"Hospital": "#DCD6CA", "Archive": "#4E6378", "HokageResidence": "#B5543C"}.get(lid, "#8A6E54")
        sh = min(6, h / 5)
        o.append(f'<rect x="{a[0]+sh:.1f}" y="{a[1]+sh:.1f}" width="{w*S:.1f}" height="{d*S:.1f}" fill="#000" opacity=".16"/>'
                 f'<rect x="{a[0]:.1f}" y="{a[1]:.1f}" width="{w*S:.1f}" height="{d*S:.1f}" fill="{base}" stroke="{INK}" stroke-opacity=".5" stroke-width="1"/>'
                 f'<line x1="{a[0]:.1f}" y1="{a[1]+d*S/2:.1f}" x2="{a[0]+w*S:.1f}" y2="{a[1]+d*S/2:.1f}" stroke="{INK}" stroke-opacity=".22" stroke-width="1"/>')
    # the exam hall's round floor
    px, pz = P(0, -64); o.append(f'<ellipse cx="{px:.1f}" cy="{pz:.1f}" rx="{34*S:.1f}" ry="{22*S:.1f}" fill="#E7D6B6" stroke="#8A6E54" stroke-width="2"/>')
    # walls
    for wid, x, z, w, d, h in walls:
        x, z, w, d = map(float, (x, z, w, d)); a = P(x - w / 2, z - d / 2)
        o.append(f'<rect x="{a[0]:.1f}" y="{a[1]:.1f}" width="{max(w*S,3):.1f}" height="{max(d*S,3):.1f}" fill="{INK if float(h)>20 else "#6A5A46"}"/>')
    # the great gate (our emblem's silhouette, from above: two pillars, the beam)
    gx, gz = P(0, 217)
    o.append(f'<rect x="{gx-30*S:.1f}" y="{gz-5:.1f}" width="{60*S:.1f}" height="10" fill="#B5543C" stroke="{INK}" stroke-width="2"/>'
             f'<rect x="{gx-26*S:.1f}" y="{gz-9:.1f}" width="10" height="18" fill="{INK}"/><rect x="{gx+26*S-10:.1f}" y="{gz-9:.1f}" width="10" height="18" fill="{INK}"/>')
    # the four duel sites
    for k, (what, x, z) in SITES.items():
        px, pz = P(x, z)
        o.append(f'<circle cx="{px:.1f}" cy="{pz:.1f}" r="{30*S:.1f}" fill="none" stroke="{SEAL}" stroke-width="3" stroke-dasharray="8 6"/>'
                 f'<circle cx="{px+24*S:.1f}" cy="{pz-24*S:.1f}" r="17" fill="{SEAL}"/><text x="{px+24*S:.1f}" y="{pz-24*S+6:.1f}" text-anchor="middle" font-family="Oswald,\'Big Shoulders Display\',sans-serif" font-weight="900" font-size="18" fill="{CREAM}">{k}</text>')
    # labels
    def label(t, x, z, size=15, col=INK, anchor="middle", w=800):
        px, pz = P(x, z)
        return (f'<text x="{px:.1f}" y="{pz:.1f}" text-anchor="{anchor}" font-family="\'Big Shoulders Display\',sans-serif" font-weight="{w}" font-size="{size}" letter-spacing="1.5" '
                f'fill="{col}" stroke="#F3EBDA" stroke-width="4" paint-order="stroke">{t}</text>')
    labs = [("THE CHAMPIONS' CLIFF", 0, -270, 20), ("HOSPITAL", -66, -128, 16), ("ACADEMY", 66, -128, 16), ("EXAM HALL", 0, -58, 16),
            ("THE PLAZA", 0, 18, 16), ("MAIN STREET", 30, 176, 15), ("THE GREAT GATE", 0, 240, 16), ("TRAINING GROUND", -140, 58, 14),
            ("THE BACK ALLEYS", 200, 24, 14), ("MARKET STREETS", 160, 86, 14), ("WEST RESIDENCES", -160, 188, 14), ("THE ROOFTOP RACE", 64, 100, 12),
            ("THE FOREST", -200, 300, 20), ("THE DEEP WOODS", -372, -210, 15), ("BATHS · WAVE 2", -362, 120, 13), ("NOODLES", -26, 100, 12)]
    for t, x, z, s in labs:
        o.append(label(t, x, z, s))
    # the old clan quarters, named as in the game today
    o.append(label("CLAN QUARTER (WEST)", -195, -150, 13, "#5A4A3A"))
    o.append(label("OLD QUARTER (EAST)", 195, -190, 13, "#5A4A3A"))
    # scale and north
    sx, sz = P(220, 340)
    o.append(f'<rect x="{sx:.1f}" y="{sz:.1f}" width="{100*S:.1f}" height="8" fill="{INK}"/><rect x="{sx+50*S:.1f}" y="{sz:.1f}" width="{50*S:.1f}" height="8" fill="{CREAM}" stroke="{INK}" stroke-width="1.5"/>'
             f'<text x="{sx:.1f}" y="{sz-8:.1f}" font-family="Figtree,sans-serif" font-weight="800" font-size="13" fill="{INK}">100 studs du plan · ×1,95 en jeu</text>')
    nx, nz = P(370, -262)
    o.append(f'<path d="M{nx:.1f} {nz-26:.1f} L{nx+12:.1f} {nz+12:.1f} L{nx:.1f} {nz+4:.1f} L{nx-12:.1f} {nz+12:.1f} Z" fill="{INK}"/><text x="{nx:.1f}" y="{nz+34:.1f}" text-anchor="middle" font-family="\'Big Shoulders Display\',sans-serif" font-weight="900" font-size="20" fill="{INK}">N</text>')
    o.append('</svg>')
    return "".join(o)

def p1():
    pw, ph = W, H
    BW, BH = 1920 + 120, int(ph) + 140
    legend = [
        ("A", "Le toit de l'hôpital", "Vague 1 · draps, citernes, verrière, chute dans la rue"),
        ("B", "L'académie et sa cour", "Vague 1 · la cloche, le mur de cibles, l'arbre à balançoire"),
        ("C", "La grande rue", "Façades à deux étages, auvents, bannières, le comptoir HOTARU"),
        ("D", "La forêt des géants", "Derrière la porte · branches à trois hauteurs, racines, ruisseau")]
    leg = "".join(f'<div style="display:flex;gap:14px;align-items:flex-start"><span style="flex:none;width:34px;height:34px;border-radius:50%;background:{SEAL};color:{CREAM};font:900 20px/34px \'Big Shoulders Display\',sans-serif;text-align:center">{k}</span>'
                  f'<div style="display:flex;flex-direction:column;gap:4px"><span style="font:800 18px/1.2 Figtree,sans-serif;color:{INK}">{t}</span><span style="font:600 14px/1.4 Figtree,sans-serif;color:#5A4A3A">{d}</span></div></div>' for k, t, d in legend)
    keys = [("#F6EEDC", "Rues et places (largeur réelle)"), ("#6E5A4A", "Toits, ombre au sud-est selon la hauteur"), (INK, "Rempart (46 studs) et murs des quartiers"),
            ("#A89478", "La falaise des champions"), ("#6F8A5A", "Forêts hors les murs"), ("#7FA3B8", "La rivière (bains, vague 2)")]
    ks = "".join(f'<div style="display:flex;gap:12px;align-items:center"><span style="flex:none;width:28px;height:16px;background:{c};border:1px solid rgba(20,16,17,.3)"></span><span style="font:600 14px/1.3 Figtree,sans-serif;color:#3A2F28">{t}</span></div>' for c, t in keys)
    html = (HEAD % "Konoha, plan").replace('lang="en"', 'lang="fr"') + (
        f'<div style="width:{BW}px;height:{BH}px;box-sizing:border-box;padding:48px 56px;background:{PAPER};font-family:Figtree,sans-serif;display:flex;gap:40px">'
        f'<div style="flex:none;width:{pw:.0f}px;display:flex;flex-direction:column;gap:14px">'
        f'<h1 style="margin:0;font:900 56px/0.95 \'Big Shoulders Display\',sans-serif;letter-spacing:1px;color:{INK}">KONOHA · LE PLAN</h1>'
        f'<div style="border:3px solid {INK};box-shadow:0 10px 30px rgba(20,16,17,.18)">{plan_svg()}</div></div>'
        f'<div style="flex:1;display:flex;flex-direction:column;gap:22px;padding-top:80px">'
        f'<p style="margin:0;font:700 17px/1.5 Figtree,sans-serif;color:#3A2F28">Le vrai plan du jeu, tiré de <code>KonohaLayout</code> : chaque toit est une maison du village actuel, à sa place et à sa taille. Nord en haut : la falaise. Sud : la grande porte, puis la forêt.</p>'
        f'<span class="lab" style="color:#7A6A58;letter-spacing:2px;font:800 13px/1 Figtree,sans-serif">LES QUATRE DÉCORS DE COMBAT</span>{leg}'
        f'<span style="margin-top:10px;color:#7A6A58;letter-spacing:2px;font:800 13px/1 Figtree,sans-serif">LÉGENDE</span>{ks}'
        f'<div style="margin-top:12px;padding:16px 18px;background:{INK};color:{CREAM};border-radius:12px;display:flex;flex-direction:column;gap:8px">'
        f'<p style="margin:0;font:800 14px/1.3 Figtree,sans-serif;color:{CK}">À TRANCHER</p>'
        f'<p style="margin:0;font:600 15px/1.45 Figtree,sans-serif">L\'académie prend la place des archives, à droite de la résidence (DEC-064). La forêt des géants est-elle bien la forêt d\'arrivée, derrière la porte ? Ou en veux-tu une seconde à l\'ouest, avec la rivière ?</p></div>'
        f'</div></div>') + tail(BW, BH, pins=False)
    write("K1_Plan.dc.html", html)
    return BW, BH

# ------------------------------------------------------------------ the four arenas
def arena_board(fname, title, hook, plan, cut, refs, ours, rules, size, palette):
    BW, BH = 1920, 1000
    r = "".join(f'<li style="margin:0 0 10px"><b>{a}</b> — {b}</li>' for a, b in refs)
    o_ = "".join(f'<li style="margin:0 0 8px">{x}</li>' for x in ours)
    ru = "".join(f'<li style="margin:0 0 8px">{x}</li>' for x in rules)
    pal = "".join(f'<span title="{n}" style="display:flex;flex-direction:column;gap:6px;align-items:center"><span style="width:56px;height:56px;border-radius:50%;background:{c};border:2px solid rgba(20,16,17,.15)"></span><span style="font:700 11px/1.2 Figtree,sans-serif;color:#5A4A3A;text-align:center;width:70px">{n}</span></span>' for c, n in palette)
    html = (HEAD % title).replace('lang="en"', 'lang="fr"') + (
        f'<div style="width:{BW}px;height:{BH}px;box-sizing:border-box;padding:48px 56px;background:{PAPER};font-family:Figtree,sans-serif;display:flex;flex-direction:column;gap:22px">'
        f'<div style="display:flex;align-items:baseline;gap:22px"><h1 style="margin:0;font:900 56px/0.95 \'Big Shoulders Display\',sans-serif;letter-spacing:1px;color:{INK}">{title}</h1>'
        f'<span style="font:700 18px/1.3 Figtree,sans-serif;color:#5A4A3A">{hook}</span></div>'
        f'<div style="display:flex;gap:36px">'
        f'<div style="flex:none;display:flex;flex-direction:column;gap:12px"><span style="font:800 13px/1 Figtree,sans-serif;letter-spacing:2px;color:#7A6A58">VU DU DESSUS · {size}</span>'
        f'<div style="background:#EDE4D2;border:3px solid {INK}">{plan}</div>'
        f'<span style="font:800 13px/1 Figtree,sans-serif;letter-spacing:2px;color:#7A6A58;margin-top:8px">EN COUPE · LES HAUTEURS</span>'
        f'<div style="background:#E4DACB;border:3px solid {INK}">{cut}</div></div>'
        f'<div style="flex:1;display:flex;flex-direction:column;gap:18px">'
        f'<section><h2 style="margin:0 0 10px;font:900 26px/1 \'Big Shoulders Display\',sans-serif;letter-spacing:2px;color:{INK}">LE DUEL D\'ICI</h2><ul style="margin:0;padding-left:20px;font:600 16px/1.45 Figtree,sans-serif;color:#2A221D">{ru}</ul></section>'
        f'<section><h2 style="margin:0 0 10px;font:900 26px/1 \'Big Shoulders Display\',sans-serif;letter-spacing:2px;color:{INK}">LES SCÈNES QUI L\'INSPIRENT</h2><ul style="margin:0;padding-left:20px;font:500 15px/1.45 Figtree,sans-serif;color:#3A2F28">{r}</ul></section>'
        f'<section><h2 style="margin:0 0 10px;font:900 26px/1 \'Big Shoulders Display\',sans-serif;letter-spacing:2px;color:{INK}">CE QUI LE REND À NOUS</h2><ul style="margin:0;padding-left:20px;font:500 15px/1.45 Figtree,sans-serif;color:#3A2F28">{o_}</ul></section>'
        f'<section style="display:flex;gap:14px;flex-wrap:wrap">{pal}</section>'
        f'</div></div></div>') + tail(BW, BH, pins=False)
    write(fname, html)

def svg_open(w, h, label):
    return f'<svg viewBox="0 0 {w} {h}" width="{w}" height="{h}" role="img" aria-label="{label}" style="display:block">'
def duelists(ax, ay, bx, by):
    return (f'<circle cx="{ax}" cy="{ay}" r="13" fill="{CK}" stroke="{INK}" stroke-width="2.5"/><text x="{ax}" y="{ay+5}" text-anchor="middle" font-family="Figtree" font-weight="800" font-size="13" fill="{INK}">1</text>'
            f'<circle cx="{bx}" cy="{by}" r="13" fill="{SEAL}" stroke="{INK}" stroke-width="2.5"/><text x="{bx}" y="{by+5}" text-anchor="middle" font-family="Figtree" font-weight="800" font-size="13" fill="{CREAM}">2</text>')
def tag(x, y, t, anchor="start", col=INK):
    halo = "#141011" if col in (CREAM,) else "#EDE4D2"
    return f'<text x="{x}" y="{y}" text-anchor="{anchor}" font-family="Figtree,sans-serif" font-weight="800" font-size="14" fill="{col}" stroke="{halo}" stroke-opacity=".55" stroke-width="3" paint-order="stroke">{t}</text>'
BRK = f'stroke="{SEAL}" stroke-width="3" stroke-dasharray="7 5" fill="none"'

def hospital():
    w, h = 760, 520
    o = [svg_open(w, h, "Hospital roof, from above")]
    o.append('<rect x="40" y="40" width="680" height="440" fill="#D8D2C6" stroke="#6A6258" stroke-width="10"/>')  # roof + parapet
    o.append('<rect x="40" y="40" width="680" height="440" fill="none" stroke="#B9B2A6" stroke-width="2" stroke-dasharray="2 10"/>')
    # tiles grid
    for x in range(80, 720, 40): o.append(f'<line x1="{x}" y1="45" x2="{x}" y2="475" stroke="#C9C2B6" stroke-width="1"/>')
    for y in range(80, 480, 40): o.append(f'<line x1="45" y1="{y}" x2="715" y2="{y}" stroke="#C9C2B6" stroke-width="1"/>')
    # skylight (breakable, falls into the ward)
    o.append(f'<rect x="300" y="190" width="160" height="110" fill="#A9C4CF" stroke="#4E6A76" stroke-width="3"/><path d="M300 245 H460 M380 190 V300" stroke="#4E6A76" stroke-width="2"/><rect x="300" y="190" width="160" height="110" {BRK}/>')
    # two copper tanks on stilts (breakable: flood)
    for cx, cy in ((140, 130), (620, 380)):
        o.append(f'<circle cx="{cx}" cy="{cy}" r="58" fill="#B87333" stroke="#6E4420" stroke-width="4"/><circle cx="{cx}" cy="{cy}" r="40" fill="none" stroke="#8C5A2A" stroke-width="3"/><circle cx="{cx}" cy="{cy}" r="62" {BRK}/>')
    o.append('<ellipse cx="620" cy="300" rx="120" ry="40" fill="#7FA3B8" opacity=".45"/>')
    # sheets on lines (hide, tear)
    for y in (100, 140):
        o.append(f'<path d="M250 {y} H560" stroke="#5A4A3A" stroke-width="2"/>')
        for x in range(262, 560, 52): o.append(f'<rect x="{x}" y="{y}" width="40" height="8" fill="#F7F4EC" stroke="#B9B2A6"/>')
    o.append('<path d="M120 300 V420" stroke="#5A4A3A" stroke-width="2"/>' + "".join(f'<rect x="116" y="{y}" width="8" height="34" fill="#F7F4EC" stroke="#B9B2A6"/>' for y in (306, 348, 390)))
    # stair hut
    o.append('<rect x="560" y="60" width="120" height="80" fill="#8A8276" stroke="#4A433A" stroke-width="3"/><rect x="600" y="140" width="40" height="8" fill="#4A433A"/>')
    # the drop to the street (south)
    o.append(f'<path d="M40 488 H720" stroke="{SEAL}" stroke-width="4"/>')
    o.append(duelists(250, 380, 520, 240))
    o += [tag(80, 222, "CITERNE"), tag(560, 470, "CITERNE", "middle"), tag(380, 182, "VERRIÈRE", "middle"), tag(405, 92, "DRAPS", "middle"),
          tag(620, 58, "ESCALIER", "middle"), tag(380, 512, "LA RUE EN BAS · ON PEUT Y TOMBER", "middle", SEAL), tag(735, 300, "→ LA FLAQUE", "end", "#2E5A6E")]
    o.append('</svg>')
    plan = "".join(o)
    c = [svg_open(w, 230, "Hospital roof, section")]
    c.append('<rect x="0" y="200" width="760" height="30" fill="#8A8276"/><rect x="60" y="110" width="640" height="90" fill="#CFC8BC" stroke="#4A433A" stroke-width="3"/>')
    c.append('<rect x="60" y="100" width="640" height="10" fill="#D8D2C6"/><rect x="56" y="92" width="8" height="18" fill="#6A6258"/><rect x="696" y="92" width="8" height="18" fill="#6A6258"/>')
    c.append('<rect x="90" y="40" width="80" height="50" rx="8" fill="#B87333"/><path d="M100 90 V100 M160 90 V100" stroke="#4A433A" stroke-width="4"/>')
    c.append('<rect x="590" y="40" width="80" height="50" rx="8" fill="#B87333"/><path d="M600 90 V100 M660 90 V100" stroke="#4A433A" stroke-width="4"/>')
    c.append('<path d="M300 100 L380 70 L460 100" fill="#A9C4CF" stroke="#4E6A76" stroke-width="3"/><rect x="300" y="120" width="160" height="70" fill="#BDB5A8" stroke="#4A433A" stroke-dasharray="4 4"/>')
    c.append('<path d="M220 50 H540" stroke="#5A4A3A" stroke-width="2"/>' + "".join(f'<rect x="{x}" y="50" width="30" height="40" fill="#F7F4EC" stroke="#B9B2A6"/>' for x in range(232, 540, 48)))
    c += [tag(380, 160, "LA SALLE EN DESSOUS", "middle"), tag(14, 196, "RUE · 24 STUDS PLUS BAS"), tag(130, 32, "6 STUDS", "middle")]
    c.append('</svg>')
    arena_board("K2_Hopital.dc.html", "A · LE TOIT DE L'HÔPITAL", "Le duel qui se joue au-dessus du village, dans le vent.",
                plan, "".join(c),
                [("Naruto, épisode 107 (manga ch. 175-182)", "le duel de deux rivaux sur le toit de l'hôpital ; deux attaques lancées l'une contre l'autre finissent dans deux réservoirs d'eau. On garde l'idée : le toit comme arène, les réservoirs qui encaissent le coup de grâce."),
                 ("Naruto, épisode 108", "les trous laissés dans les réservoirs racontent qui a frappé le plus fort. Chez nous, la citerne crevée laisse une flaque : la trace du duel reste."),
                 ("Le toit-terrasse japonais (références réelles)", "le linge qui sèche, l'escalier qui débouche sur le toit, le garde-corps bas : c'est ce qui rend le lieu crédible.")],
                ["Des citernes de cuivre rondes sur pilotis, pas des réservoirs gris.", "Les draps blancs, notre élément : ils cachent, ils se déchirent, ils claquent.",
                 "La verrière au milieu : un sol qui casse, et la chute dans la salle en dessous.", "Le bord ouvert sur la rue : on ne perd pas, on continue en bas."],
                ["Deux duellistes au milieu des draps, la ville en contrebas.", "Une citerne frappée fort crève : la flaque glisse (on dérape un peu), le duel est trempé.",
                 "Un drap touché se déchire et tombe : la cachette disparaît.", "La verrière cède sous un coup lourd : les deux tombent dans la salle, le combat continue.",
                 "Un coup qui projette au bord : chute dans la rue, 24 studs plus bas."],
                "68 × 44 studs du plan", [("#D8D2C6", "Dalles"), ("#B87333", "Cuivre"), ("#F7F4EC", "Draps"), ("#A9C4CF", "Verrière"), ("#6A6258", "Garde-corps"), ("#7FA3B8", "Flaque")])

def academy():
    w, h = 760, 520
    o = [svg_open(w, h, "Academy yard, from above")]
    o.append('<rect x="20" y="20" width="720" height="480" fill="#E3D6BC"/>')
    o.append('<rect x="60" y="30" width="640" height="120" fill="#4E6378" stroke="#2E3B48" stroke-width="4"/><path d="M60 90 H700" stroke="#2E3B48" stroke-width="2"/>')  # long slate roof
    o.append('<rect x="340" y="150" width="80" height="20" fill="#7A5E48"/>')  # porch
    # target wall (breakable boards) east
    o.append('<rect x="660" y="200" width="24" height="260" fill="#8A6E54" stroke="#4A3828" stroke-width="3"/>' + "".join(f'<circle cx="672" cy="{y}" r="9" fill="#F2EDE4" stroke="{SEAL}" stroke-width="4"/>' for y in (230, 280, 330, 380, 430)) + f'<rect x="656" y="196" width="32" height="268" {BRK}/>')
    # bell on its post (north-west of yard)
    o.append(f'<circle cx="130" cy="210" r="22" fill="#B8862F" stroke="#6E4E1A" stroke-width="3"/><rect x="126" y="232" width="8" height="20" fill="#4A3828"/>')
    # the swing tree (south-west), climbable crown
    o.append('<circle cx="150" cy="400" r="78" fill="#5F7A4E" stroke="#3A4D30" stroke-width="3"/><circle cx="150" cy="400" r="14" fill="#4A3828"/><path d="M190 380 H230" stroke="#4A3828" stroke-width="4"/><rect x="214" y="372" width="22" height="10" fill="#8A6E54"/>')
    # practice posts
    for x, y in ((330, 300), (390, 330), (450, 300)): o.append(f'<circle cx="{x}" cy="{y}" r="12" fill="#8A6E54" stroke="#4A3828" stroke-width="3"/>')
    # sand pit
    o.append('<rect x="470" y="380" width="150" height="90" rx="10" fill="#EAD9AE" stroke="#BFA470" stroke-width="2"/>')
    # low wall to street (south) with gate gap
    o.append('<path d="M20 496 H330 M430 496 H740" stroke="#6A5A46" stroke-width="8"/>')
    o.append(duelists(300, 400, 520, 250))
    o += [tag(380, 72, "LE LONG TOIT D'ARDOISE · ON Y MONTE", "middle", CREAM), tag(130, 270, "LA CLOCHE", "middle"), tag(150, 495, "L'ARBRE À BALANÇOIRE", "middle"),
          tag(390, 280, "POTEAUX", "middle"), tag(545, 430, "BAC À SABLE", "middle"), tag(650, 190, "MUR DE CIBLES", "end"), tag(380, 516, "LA RUE", "middle")]
    o.append('</svg>')
    c = [svg_open(w, 230, "Academy, section")]
    c.append('<rect x="0" y="200" width="760" height="30" fill="#BFA470"/><rect x="40" y="70" width="300" height="130" fill="#D8CCB4" stroke="#4A3828" stroke-width="3"/><path d="M20 76 L190 20 L360 76 Z" fill="#4E6378" stroke="#2E3B48" stroke-width="3"/>')
    c.append('<path d="M520 200 V110" stroke="#4A3828" stroke-width="12"/><ellipse cx="520" cy="90" rx="90" ry="55" fill="#5F7A4E"/><path d="M560 110 V160" stroke="#4A3828" stroke-width="2"/><rect x="548" y="160" width="24" height="6" fill="#8A6E54"/>')
    c.append('<path d="M420 200 V130" stroke="#4A3828" stroke-width="6"/><path d="M405 130 H435" stroke="#4A3828" stroke-width="4"/><path d="M410 132 Q420 150 430 132" fill="#B8862F"/>')
    c.append('<rect x="700" y="120" width="20" height="80" fill="#8A6E54"/>')
    c += [tag(190, 140, "TOIT · 18 STUDS", "middle"), tag(520, 30, "CIME · 22 STUDS", "middle"), tag(420, 118, "CLOCHE", "middle"), tag(710, 112, "CIBLES", "middle")]
    c.append('</svg>')
    arena_board("K3_Academie.dc.html", "B · L'ACADÉMIE ET SA COUR", "Le duel des débuts : la cloche sonne, on se mesure devant l'école.",
                "".join(o), "".join(c),
                [("Naruto, épisode 1", "le garçon seul sur la balançoire devant l'académie pendant que les autres fêtent leur diplôme. On garde l'arbre et sa balançoire : le lieu des solitaires et des revanches."),
                 ("Naruto, épisodes 4 et 5 (le test des clochettes)", "une cloche à arracher, un maître qui attend. Chez nous, la cloche est dans la cour : la frapper lance un défi."),
                 ("Naruto, épisodes 1 (le diplôme) et 20 à 26 (l'examen, salle 301)", "l'école comme point de départ de tous les duels : on la reconnaît à son grand bâtiment et à sa cour ouverte.")],
                ["Un long toit bleu ardoise d'un seul tenant, pas la tour ronde rouge de l'anime.", "Notre cloche dorée sur son poteau, et un mur de cibles peintes en planches qui cassent.",
                 "La balançoire est une planche sur une branche basse : l'idée, pas le dessin.", "Notre emblème (La Porte) sur l'enseigne au-dessus de l'entrée."],
                ["Frapper la cloche lance le défi : celui qui la frappe désigne son adversaire dans la cour.", "Les planches du mur de cibles cassent sous les projectiles : des trous qui restent.",
                 "La cime de l'arbre et le long toit sont deux hauteurs où se percher.", "Les poteaux d'entraînement servent de couvert bas et se brisent au coup lourd."],
                "72 × 48 studs du plan", [("#4E6378", "Ardoise"), ("#D8CCB4", "Enduit"), ("#B8862F", "Cloche"), ("#E3D6BC", "Cour"), ("#5F7A4E", "Arbre"), ("#C3121D", "Cibles")])

def street():
    w, h = 760, 520
    o = [svg_open(w, h, "Main street, from above")]
    o.append('<rect x="0" y="0" width="760" height="520" fill="#E9DDC6"/>')
    o.append('<rect x="270" y="0" width="220" height="520" fill="#F6EEDC"/>')  # the street, 28 wide -> scaled
    # facades both sides with awnings
    for i, y in enumerate(range(10, 510, 100)):
        o.append(f'<rect x="60" y="{y}" width="200" height="90" fill="#6E5A4A" stroke="{INK}" stroke-opacity=".5"/><rect x="236" y="{y+10}" width="34" height="70" fill="#A8432E" opacity=".85"/>')
        o.append(f'<rect x="500" y="{y}" width="200" height="90" fill="#7A5E48" stroke="{INK}" stroke-opacity=".5"/><rect x="490" y="{y+10}" width="34" height="70" fill="#2F4A7A" opacity=".85"/>')
    # the cross alley
    o.append('<rect x="0" y="300" width="270" height="40" fill="#EFE5CF"/><rect x="490" y="200" width="270" height="34" fill="#EFE5CF"/>')
    # banners across the street (tear)
    for y in (120, 260, 420): o.append(f'<path d="M270 {y} H490" stroke="#5A4A3A" stroke-width="2"/><rect x="330" y="{y-6}" width="100" height="12" fill="#B5543C"/><rect x="326" y="{y-10}" width="108" height="20" {BRK}/>')
    # carts and barrels (cover, break)
    o.append(f'<rect x="300" y="170" width="44" height="70" rx="4" fill="#8A6E54" stroke="#4A3828" stroke-width="3"/><rect x="296" y="166" width="52" height="78" {BRK}/>')
    for x, y in ((450, 360), (466, 380), (440, 384)): o.append(f'<circle cx="{x}" cy="{y}" r="11" fill="#7A5E48" stroke="#4A3828" stroke-width="2"/>')
    # the noodle counter (west, lower)
    o.append(f'<rect x="200" y="430" width="70" height="60" fill="#A8432E" stroke="{INK}" stroke-width="2"/><circle cx="235" cy="424" r="10" fill="#E3A64A"/>')
    o.append(duelists(380, 330, 380, 190))
    o += [tag(380, 506, "LA GRANDE RUE · 28 STUDS", "middle"), tag(130, 326, "RUELLE", "middle"), tag(625, 222, "RUELLE", "middle"),
          tag(235, 470, "HOTARU", "middle", CREAM), tag(322, 158, "CHARRETTE", "middle"), tag(455, 410, "TONNEAUX", "middle"), tag(380, 112, "BANNIÈRES", "middle")]
    o.append('</svg>')
    c = [svg_open(w, 230, "Main street, section")]
    c.append('<rect x="0" y="200" width="760" height="30" fill="#BFA470"/>')
    c.append('<rect x="40" y="60" width="210" height="140" fill="#D8CCB4" stroke="#4A3828" stroke-width="3"/><path d="M30 66 L145 30 L260 66 Z" fill="#6E5A4A"/><path d="M250 120 L300 140" stroke="#A8432E" stroke-width="8"/><rect x="60" y="100" width="170" height="10" fill="#4A3828"/>')
    c.append('<rect x="510" y="60" width="210" height="140" fill="#D8CCB4" stroke="#4A3828" stroke-width="3"/><path d="M500 66 L615 30 L730 66 Z" fill="#7A5E48"/><path d="M510 120 L460 140" stroke="#2F4A7A" stroke-width="8"/><rect x="530" y="100" width="170" height="10" fill="#4A3828"/>')
    c.append('<path d="M250 90 Q380 110 510 90" stroke="#5A4A3A" stroke-width="2" fill="none"/><rect x="340" y="96" width="80" height="40" fill="#B5543C"/>')
    c += [tag(145, 92, "BALCON · 9 STUDS", "middle"), tag(615, 92, "BALCON", "middle"), tag(380, 160, "BANNIÈRE", "middle"), tag(145, 24, "TOITS · 14 À 21 STUDS", "middle")]
    c.append('</svg>')
    arena_board("K4_GrandeRue.dc.html", "C · LA GRANDE RUE", "Le duel en pleine ville : les passants s'écartent, les façades encaissent.",
                "".join(o), "".join(c),
                [("Naruto, épisode 1", "la course-poursuite dans les rues après la farce sur la falaise : la rue principale, ses toits et ses passants. On garde le sentiment d'une rue vivante qu'on traverse en courant sur les toits."),
                 ("Naruto, épisodes 80 et 81", "deux intrus en manteau à l'entrée du village, dans les rues et au salon de thé, puis le combat au bord de l'eau. On garde la tension : un duel qui commence au milieu des gens."),
                 ("Naruto Shippūden, épisodes 157 à 175 (l'attaque du village)", "les façades qui cèdent, la rue ouverte. Chez nous c'est le mur qui casse (le pilote « WATCH THE WALL »), sans détruire la ville.")],
                ["Nos façades de deux étages, enduit chaud, auvents brique et indigo, nos bannières rouges en travers.", "Le comptoir HOTARU et sa lanterne, pas l'échoppe de ramen de l'anime.",
                 "Des charrettes et des tonneaux en couvert : des objets à nous, à l'échelle des personnages.", "Notre emblème sur les bannières et les lanternes de la rue."],
                ["Les passants s'écartent quand le duel commence ; deux duellistes, une rue de 28 studs.", "Les murs de façade cassent (W3) : on traverse une maison pour finir dans la ruelle.",
                 "Les bannières en travers se déchirent au passage ; les balcons portent la course au mur.", "Charrettes et tonneaux : couverts bas qui volent en éclats."],
                "la rue : 28 × 170 studs du plan", [("#E9DDC6", "Enduit"), ("#A8432E", "Auvent brique"), ("#2F4A7A", "Noren indigo"), ("#B5543C", "Bannière"), ("#E3A64A", "Lanterne"), ("#6E5A4A", "Toit")])

def forest():
    w, h = 760, 520
    o = [svg_open(w, h, "The forest of giants, from above")]
    o.append('<rect x="0" y="0" width="760" height="520" fill="#7E9466"/>')
    rnd = random.Random(3)
    for _ in range(120):
        x, y, r = rnd.uniform(0, 760), rnd.uniform(0, 520), rnd.uniform(4, 12)
        o.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r:.0f}" fill="#5F7A4E" opacity=".5"/>')
    # the stream (diagonal) with stones and a fallen log bridge
    o.append('<path d="M0 420 Q200 380 360 300 T760 140" stroke="#7FA3B8" stroke-width="44" fill="none" stroke-linecap="round"/>')
    for x, y in ((200, 372), (300, 330), (480, 250), (620, 196)): o.append(f'<ellipse cx="{x}" cy="{y}" rx="14" ry="9" fill="#9A9488" stroke="#5A5448" stroke-width="2"/>')
    o.append('<rect x="380" y="230" width="22" height="130" rx="10" fill="#6E5236" stroke="#3E2E1E" stroke-width="3" transform="rotate(55 391 295)"/>')
    # giant trees with branch platforms (three heights: tones)
    for cx, cy, r in ((150, 150, 56), (560, 380, 64), (340, 110, 44), (640, 80, 40), (110, 470, 40)):
        o.append(f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="#4A3828" stroke="#2E2216" stroke-width="4"/>')
        for a in (20, 140, 260):
            ra = math.radians(a)
            ex, ey = cx + math.cos(ra) * (r + 60), cy + math.sin(ra) * (r + 60)
            o.append(f'<path d="M{cx+math.cos(ra)*r:.0f} {cy+math.sin(ra)*r:.0f} L{ex:.0f} {ey:.0f}" stroke="#6E5236" stroke-width="12" stroke-linecap="round"/><circle cx="{ex:.0f}" cy="{ey:.0f}" r="9" fill="#A6C27E" stroke="#4F6B45" stroke-width="2"/>')
    # root arches (tunnels)
    for cx, cy in ((260, 200), (470, 440)):
        o.append(f'<path d="M{cx-40} {cy} Q{cx} {cy-40} {cx+40} {cy}" stroke="#6E5236" stroke-width="10" fill="none"/>')
    o.append(duelists(250, 300, 470, 200))
    o += [tag(150, 150, "GÉANT", "middle", CREAM), tag(560, 380, "GÉANT", "middle", CREAM), tag(260, 186, "ARCHE DE RACINES", "middle"),
          tag(540, 168, "RUISSEAU", "middle", "#1E3A48"), tag(420, 340, "TRONC COUCHÉ", "middle"), tag(30, 30, "• BRANCHE OÙ SE POSER", "start", "#2E4A28")]
    o.append('</svg>')
    c = [svg_open(w, 230, "Forest of giants, section")]
    c.append('<rect x="0" y="206" width="760" height="24" fill="#5F7A4E"/><path d="M300 206 Q380 230 460 206" fill="#7FA3B8"/>')
    for x in (120, 600):
        c.append(f'<rect x="{x-26}" y="10" width="52" height="196" fill="#4A3828"/><path d="M{x-26} 206 Q{x-60} 206 {x-80} 220 M{x+26} 206 Q{x+60} 206 {x+80} 220" stroke="#4A3828" stroke-width="10" fill="none"/>')
        for y, d in ((150, 1), (100, -1), (50, 1)):
            c.append(f'<path d="M{x} {y} L{x+d*110} {y-8}" stroke="#6E5236" stroke-width="10" stroke-linecap="round"/><ellipse cx="{x+d*110}" cy="{y-12}" rx="14" ry="5" fill="#A6C27E"/>')
    c += [tag(250, 140, "BRANCHE · 9 STUDS"), tag(380, 40, "BRANCHE · 30 STUDS", "middle"), tag(250, 94, "BRANCHE · 19 STUDS"), tag(380, 198, "RUISSEAU", "middle", "#1E3A48")]
    c.append('</svg>')
    arena_board("K5_Foret.dc.html", "D · LA FORÊT DES GÉANTS", "Le duel en hauteur : d'une branche à l'autre, au-dessus du ruisseau.",
                "".join(o), "".join(c),
                [("Naruto, épisodes 27 à 34 (la forêt de l'examen)", "des arbres immenses, des combats sur les branches, des racines où l'on se cache. On garde l'échelle : des troncs qui rendent les ninjas minuscules et un duel à trois hauteurs."),
                 ("Naruto, épisodes 4 et 5 (le terrain d'entraînement)", "la clairière, la rivière, l'herbe haute où l'on se cache. On garde le ruisseau et ses pierres."),
                 ("Naruto, épisode 1 (la nuit dans la forêt)", "le duel de nuit entre les arbres pour défendre quelqu'un. On garde la forêt comme le lieu des duels sérieux, loin du village.")],
                ["Nos géants : écorce brun chaud, branches plates où se poser, des cimes claires.", "Des arches de racines qu'on traverse en courant, un tronc couché sur le ruisseau.",
                 "Pas de clôture ni de tour : la forêt est juste derrière notre porte.", "Les mêmes arbres que le bond ciblé : on y arrive en sautant."],
                ["Trois hauteurs (9, 19 et 30 studs) : le bond ciblé passe de branche en branche.", "Tomber dans le ruisseau ralentit ; les pierres sont des appuis.",
                 "Les arches de racines coupent la vue : on s'y cache, on en surgit.", "Le tronc couché casse au coup lourd et tombe dans l'eau."],
                "72 × 48 studs du plan", [("#4A3828", "Écorce"), ("#6E5236", "Branches"), ("#A6C27E", "Cimes"), ("#7E9466", "Sous-bois"), ("#7FA3B8", "Ruisseau"), ("#9A9488", "Pierres")])

BW, BH = p1()
hospital(); academy(); street(); forest()
import json
cj = os.path.join(ROOT, "canvas.json")
c = json.load(open(cj))
if not any(p["id"] == "plan" for p in c["pages"]):
    c["pages"].append({"id": "plan", "name": "4 · Konoha : le plan et 4 décors de combat"})
c["boards"]["K1_Plan.dc.html"] = {"x": 0, "y": 0, "w": BW, "h": BH, "title": "Konoha · le plan", "page": "plan"}
for i, n in enumerate(["K2_Hopital", "K3_Academie", "K4_GrandeRue", "K5_Foret"]):
    c["boards"][n + ".dc.html"] = {"x": BW + 80 + (i % 2) * 2000, "y": (i // 2) * 1080, "w": 1920, "h": 1000, "title": ["A · le toit de l'hôpital", "B · l'académie", "C · la grande rue", "D · la forêt des géants"][i], "page": "plan"}
for n in ["K1_Plan", "K2_Hopital", "K3_Academie", "K4_GrandeRue", "K5_Foret"]:
    if n + ".dc.html" not in c["order"]: c["order"].append(n + ".dc.html")
c["notes"]["t4"] = {"x": 0, "y": -300, "text": "Konoha : le plan du jeu et quatre décors de combat (DEC-064)", "kind": "title1", "maxW": BW + 4000, "page": "plan"}
json.dump(c, open(cj, "w"), ensure_ascii=False)
print("plan", BW, BH)
