#!/usr/bin/env python3
# Konoha d'après la carte de l'œuvre (envoyée par François le 22/12) : carte de travail à l'échelle du jeu,
# et les bâtiments de référence. Pour l'ANIMATEUR (modèles) et le DEV (le plan qui remplace le plan de jeu 01).
import os, json
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "konoha_arena_lib.py")).read())
FIG = "Figtree,sans-serif"; BIG = "'Big Shoulders Display',sans-serif"
A = {k: "/_blob/" + v for k, v in {
    "map": "f41e46fb9e99212de573e13423af54e7", "fanmap": "4c1160b0bf01d79193f54a082b85de6b", "h1": "846e6aaea169b0002bfab149762bf257",
    "h2": "ee94a76be39b6090db57d907ba222610", "h3": "fa6170e095e46fd029cf81fa0bcdaddc", "aca": "b61df95ab12b15e4107a150e671855fa",
    "s1": "9b18ce11e42a38e6da1c1b1b021d9d6e", "s2": "d9fc7764d06b2bfa2414b5f773e60ee7", "s3": "3a2e056e9ae7a3b712debed5692d77c6", "s4": "3cdb47de9e3268cfbd183ed043b7e8e0"}.items()}

# the map: source 696 x 778, shown at 2x. The wall: centre (338, 430), radius 322 (source px).
MW, MH, CX, CY, R = 1392, 1556, 676, 860, 644
DIAM = 1800                                   # studs inside the wall, gate to cliff
PX = 2 * R / DIAM                             # px per stud
def stud(sx, sy):                             # source px -> studs (x east, z south; the gate is east)
    return round((sx - 338) / (R / 2) * DIAM / 2), round((sy - 430) / (R / 2) * DIAM / 2)
def disp(x, z): return CX + x * PX, CY + z * PX

PLACES = [  # n, name, source px, wave
    (1, "La grande porte", (660, 430), 1), (3, "Le bâtiment du Kage", (75, 437), 1), (2, "La falaise des visages", (25, 430), 1),
    (20, "Le comptoir de ramen", (395, 447), 1), (16, "L'hôpital", (343, 487), 1), (18, "L'académie", (125, 407), 1),
    (4, "Le stade (tournoi)", (332, 527), 1), (29, "Confiserie", (458, 447), 1), (28, "Salon de dango", (487, 412), 1), (37, "Le poste de police", (270, 451), 1),
    (19, "La résidence du Kage", (196, 380), 2), (13, "Le domaine Hyûga", (192, 560), 2), (14, "Le quartier Uchiha", (406, 583), 2),
    (24, "Le cimetière", (432, 322), 2), (25, "Les sources chaudes", (418, 698), 2), (31, "La rivière Naka", (535, 565), 2),
    (15, "La forêt de la mort", (473, 172), 3), (6, "La stèle du souvenir", (58, 202), 3)]
OTHER = "5 forêt Nara · 7 Aburame · 8 Akimichi · 9 Senju · 10 chenils Inuzuka · 11 Nara · 12 Yamanaka · 17 QG ANBU · 21 salle d'attente des jônin · 22 archives · 23 volière · 26 renseignement · 27 bibliothèque · 30 barbecue · 32 sanctuaire Naka · 33 bar · 34 galettes Uchiha · 35 fleuriste Yamanaka · 36 prison · 38 Sarutobi · 39 Uzumaki"
WAVE = {1: SEAL, 2: "#9A5F0A", 3: "#3F5E7A"}

def overlay():
    o = [f'<svg viewBox="0 0 {MW} {MH}" width="{MW}" height="{MH}" style="position:absolute;inset:0">']
    cols = "ABCDEFGHI"
    for i in range(10):                        # 200-stud squares
        x, _ = disp(-900 + 200 * i, 0); _, y = disp(0, -900 + 200 * i)
        o.append(f'<line x1="{x:.0f}" y1="{CY-R}" x2="{x:.0f}" y2="{CY+R}" stroke="#141011" stroke-opacity=".28" stroke-width="1.5"/>')
        o.append(f'<line x1="{CX-R}" y1="{y:.0f}" x2="{CX+R}" y2="{y:.0f}" stroke="#141011" stroke-opacity=".28" stroke-width="1.5"/>')
    for i in range(9):
        x, _ = disp(-800 + 200 * i, 0); _, y = disp(0, -800 + 200 * i)
        o.append(f'<text x="{x:.0f}" y="{CY-R-10}" text-anchor="middle" font-family="{BIG}" font-weight="900" font-size="26" fill="#141011">{cols[i]}</text>')
        o.append(f'<text x="{CX-R-14}" y="{y+9:.0f}" text-anchor="end" font-family="{BIG}" font-weight="900" font-size="26" fill="#141011">{i+1}</text>')
    # wave 1: the axis from the gate to the cliff and its two sides
    a, b = disp(-860, -180), disp(900, 330)
    o.append(f'<rect x="{a[0]:.0f}" y="{a[1]:.0f}" width="{b[0]-a[0]:.0f}" height="{b[1]-a[1]:.0f}" rx="28" fill="{SEAL}" fill-opacity=".07" stroke="{SEAL}" stroke-width="5" stroke-dasharray="18 10"/>')
    o.append(f'<text x="{a[0]+18:.0f}" y="{b[1]-16:.0f}" font-family="{BIG}" font-weight="900" font-size="30" letter-spacing="2" fill="{SEAL}" stroke="#F4EFE6" stroke-width="5" paint-order="stroke">VAGUE 1 · DE LA PORTE À LA FALAISE</text>')
    for n, name, (sx, sy), w in PLACES:
        x, y = 2 * sx, 2 * sy
        o.append(f'<circle cx="{x}" cy="{y}" r="21" fill="{WAVE[w]}" stroke="#F4EFE6" stroke-width="4"/><text x="{x}" y="{y+8}" text-anchor="middle" font-family="{BIG}" font-weight="900" font-size="22" fill="#F4EFE6">{n}</text>')
    o.append('</svg>')
    return "".join(o)

def kk1():
    BW, BH = MW + 700 + 150, MH + 190
    rows = "".join(
        f'<div style="display:flex;gap:10px;align-items:baseline"><span style="flex:none;width:30px;height:30px;border-radius:50%;background:{WAVE[w]};color:{CREAM};font:900 17px/30px {BIG};text-align:center">{n}</span>'
        f'<span style="font:800 15px/1.3 {FIG};color:{INK};flex:1">{name}</span><span style="font:700 13px/1.3 {FIG};color:#5A4A3A;font-variant-numeric:tabular-nums">{x:+d} · {z:+d}</span></div>'
        for n, name, s, w in PLACES for x, z in [stud(*s)])
    html = (HEAD % "Konoha, carte de travail").replace('lang="en"', 'lang="fr"') + (
        f'<div style="width:{BW}px;height:{BH}px;box-sizing:border-box;padding:44px 52px;background:{PAPER};font-family:{FIG};display:flex;gap:44px">'
        f'<div style="flex:none;display:flex;flex-direction:column;gap:14px"><h1 style="margin:0;font:900 54px/0.95 {BIG};color:{INK}">KONOHA · LA CARTE DE TRAVAIL</h1>'
        f'<div style="position:relative;width:{MW}px;height:{MH}px;border:3px solid {INK}"><img src="{A["map"]}" width="{MW}" height="{MH}" alt="Carte de Konoha (référence)" style="display:block">{overlay()}</div></div>'
        f'<div style="flex:1;display:flex;flex-direction:column;gap:16px;padding-top:72px">'
        f'<p style="margin:0;font:700 17px/1.5 {FIG};color:#2A221D">Ta carte, telle quelle : c\'est elle que l\'ANIMATEUR et le DEV suivent maintenant. Elle remplace le plan de jeu 01.</p>'
        f'<div style="background:{INK};color:{CREAM};border-radius:12px;padding:16px 18px;display:flex;flex-direction:column;gap:6px">'
        f'<span style="font:800 13px/1 {FIG};letter-spacing:2px;color:{CK}">L\'ÉCHELLE</span>'
        f'<span style="font:600 15px/1.45 {FIG}">Le mur fait <b>{DIAM} studs</b> de diamètre : de la porte à la falaise, 43 s en courant (42 studs/s). Une case de la grille = 200 studs. Les maisons gardent la taille humaine du plan 01 : il y en a donc beaucoup plus.</span></div>'
        f'<span style="font:800 13px/1 {FIG};letter-spacing:2px;color:#7A6A58">LES LIEUX, POSITION EN STUDS (EST · SUD), À ±20</span>'
        f'<div style="display:flex;flex-direction:column;gap:7px">{rows}</div>'
        f'<div style="display:flex;gap:16px;font:700 13px/1.3 {FIG};color:#3A2F28"><span><b style="color:{SEAL}">●</b> vague 1</span><span><b style="color:#9A5F0A">●</b> vague 2</span><span><b style="color:#3F5E7A">●</b> vague 3</span></div>'
        f'<p style="margin:0;font:600 13px/1.45 {FIG};color:#5A4A3A">Les autres, vague 3 : {OTHER}.</p>'
        f'</div></div>') + tail(BW, BH, pins=False)
    write("KK1_Carte.dc.html", html)
    return BW, BH

def kk2():
    BW, BH = 2400, 1250
    def fig(k, cap, w):
        return f'<figure style="margin:0;display:flex;flex-direction:column;gap:6px;width:{w}px"><img src="{A[k]}" width="{w}" alt="{cap}" style="display:block;border:2px solid {INK};border-radius:6px"><figcaption style="font:600 13px/1.35 {FIG};color:#3A2F28">{cap}</figcaption></figure>'
    keep = ["Enduits blancs et crème, des bandeaux de toit orange et turquoise qui font le tour des bâtiments.",
            "Des tours rondes et des bâtiments en arrondi, des toits coniques jaunes, des citernes sur les toits.",
            "Des câbles noirs qui courent d'un bâtiment à l'autre et sur les façades.",
            "L'hôpital : un long bâtiment blanc à 3 étages, auvents jaunes à chaque fenêtre, toit bleu clair, grillage tout autour du toit, citerne grise et kiosque jaune.",
            "L'académie : le bâtiment rond aux bandeaux orange, la porte rouge, l'arbre et sa balançoire devant le mur.",
            "La rue : maisons serrées de 2 à 5 étages, couleurs vives, la grande avenue droite de la porte à la falaise."]
    li = "".join(f'<li style="margin:0 0 7px">{x}</li>' for x in keep)
    html = (HEAD % "Konoha, bâtiments de référence").replace('lang="en"', 'lang="fr"') + (
        f'<div style="width:{BW}px;height:{BH}px;box-sizing:border-box;padding:44px 52px;background:{PAPER};font-family:{FIG};display:flex;flex-direction:column;gap:20px">'
        f'<div style="display:flex;align-items:baseline;gap:22px"><h1 style="margin:0;font:900 54px/0.95 {BIG};color:{INK}">LES BÂTIMENTS DE L\'ŒUVRE</h1>'
        f'<span style="font:700 18px/1.3 {FIG};color:#5A4A3A">Ce que l\'ANIMATEUR modélise dans Blender, à notre taille et dans notre rendu.</span></div>'
        f'<div style="display:flex;gap:18px">{fig("h2", "L\'hôpital, façade (modèle Sketchfab, référence)", 560)}{fig("h1", "L\'hôpital, le toit du duel", 560)}{fig("h3", "L\'hôpital, le côté", 560)}{fig("aca", "L\'académie et la balançoire (l\'anime)", 560)}</div>'
        f'<span style="font:800 13px/1 {FIG};letter-spacing:2px;color:#7A6A58">LE VILLAGE EN 3D QUE TU AS ENVOYÉ (RENDUS DE CONTRÔLE, POUR LES VOLUMES)</span>'
        f'<div style="display:flex;gap:18px">{fig("s1", "Vers la falaise", 560)}{fig("s2", "Depuis l\'est", 560)}{fig("s3", "La falaise et le bâtiment du Kage", 560)}{fig("s4", "Le centre", 560)}</div>'
        f'<div style="display:flex;gap:40px"><section style="flex:1.3"><h2 style="margin:0 0 10px;font:900 26px/1 {BIG};letter-spacing:2px;color:{INK}">CE QU\'ON GARDE</h2><ul style="margin:0;padding-left:20px;font:600 15px/1.45 {FIG};color:#2A221D">{li}</ul></section>'
        f'<section style="flex:1;background:{INK};color:{CREAM};border-radius:12px;padding:18px 20px;align-self:flex-start"><h2 style="margin:0 0 10px;font:900 22px/1 {BIG};letter-spacing:2px;color:{CK}">À NE PAS FAIRE</h2>'
        f'<p style="margin:0;font:600 15px/1.5 {FIG}">Le village 3D envoyé est extrait d\'un jeu Naruto du commerce : on le regarde pour les volumes et les couleurs, on n\'en met aucun fichier dans le jeu (modèle ni texture). Tout est refait dans Blender (DEC-065).</p></section></div>'
        f'</div>') + tail(BW, BH, pins=False)
    write("KK2_Batiments.dc.html", html)
    return BW, BH

b1 = kk1(); b2 = kk2()
cj = os.path.join(ROOT, "canvas.json")
c = json.load(open(cj))
if not any(p["id"] == "oeuvre" for p in c["pages"]):
    c["pages"].append({"id": "oeuvre", "name": "5 · Konoha d'après l'œuvre"})
c["boards"]["KK1_Carte.dc.html"] = {"x": 0, "y": 0, "w": b1[0], "h": b1[1], "title": "Konoha · la carte de travail", "page": "oeuvre"}
c["boards"]["KK2_Batiments.dc.html"] = {"x": b1[0] + 120, "y": 0, "w": b2[0], "h": b2[1], "title": "Les bâtiments de l'œuvre", "page": "oeuvre"}
for n in ("KK1_Carte.dc.html", "KK2_Batiments.dc.html"):
    if n not in c["order"]: c["order"].append(n)
json.dump(c, open(cj, "w"), ensure_ascii=False)
print(b1, b2, [(n, stud(*s)) for n, _, s, _ in PLACES][:6])
