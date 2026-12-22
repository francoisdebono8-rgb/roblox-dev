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



# ---- arenas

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
    return plan, "".join(c)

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
    return "".join(o), "".join(c)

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
    return "".join(o), "".join(c)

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
    return "".join(o), "".join(c)
