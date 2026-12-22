#!/usr/bin/env python3
# Konoha · l'ambiance : la cible de François (vidéo Unreal de Harsh Sharma), traduite en règles Roblox pour l'ANIMATEUR et le DEV.
import os, json
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "konoha_arena_lib.py")).read())
FIG = "Figtree,sans-serif"; BIG = "'Big Shoulders Display',sans-serif"
IM = ["f061a5da9b2dac79cacca212124b7486", "0647fe8fa246eb164088f886a8c9d17e", "7500f736e7e2f525832b1b0ae1324ed6",
      "8ef6dcf58eac3b16fdb7841ff5363496", "ff9319c93344649a96b29c60acb1a524", "a6b6b5d928a34922eb968380b52bd751"]
CAP = ["0:22 · le sanctuaire : portique rouge, toits de tuiles bleu-gris, lanternes de pierre", "0:38 · la rue : bois sombre, fils et poteaux, guirlande de lanternes",
       "0:55 · un long bâtiment bas, la falaise au loin", "1:12 · le bâtiment du Kage : bandeaux rouges, bardeaux de bois, câbles",
       "1:28 · la grande avenue à contre-jour, fanions et lanternes en travers", "1:40 · d'en haut : la porte, l'avenue droite, le village noyé dans la forêt"]
RULES = [
    ("La lumière", "Fin d'après-midi : soleil bas et chaud, à contre-jour dans l'axe de l'avenue. Un voile de brume dorée au loin. Ni blanc écran ni nuit : des ombres longues mais lisibles."),
    ("Le sol", "Terre battue sableuse, large, jamais pavée dans les rues : des feuilles et des débris posés dessus, plus foncée au pied des murs. Pavés et dalles réservés aux cours et aux sanctuaires."),
    ("Les maisons", "Bois sombre usé, papier aux fenêtres, deux étages, des toits qui débordent. Des façades crème et ocre à côté, pour casser le bois. Rien de neuf ni de propre."),
    ("Ce qui pend", "Des fils et des poteaux partout. Des guirlandes de lanternes en papier et des fanions de couleur tendus en travers de chaque rue, à hauteur de toit."),
    ("La lumière des lanternes", "Chaque lanterne brille doucement, même de jour : un halo chaud, jamais un néon."),
    ("La forêt", "Le village est posé dans une forêt épaisse : de grands arbres dépassent des toits, des murs d'arbres ferment chaque fond de rue. La falaise se voit au-dessus des arbres."),
]
ROBLOX = ["Lighting : heure 16 h 30, soleil orange pâle, ombres douces (Future).", "Atmosphere : densité légère, brume dorée, éclat du soleil (Glare, Haze).",
          "SunRays faibles, Bloom léger pour les lanternes, ColorCorrection un peu chaude et un peu moins saturée.",
          "Matières : bois vieilli, terre sableuse, papier ; aucune matière lisse ou neuve.", "Ce que Roblox ne fera pas comme Unreal : l'herbe fine et la brume en volume. On le remplace par des touffes et la brume de l'Atmosphere."]
def board():
    BW, BH = 2400, 1400
    figs = "".join(f'<figure style="margin:0;display:flex;flex-direction:column;gap:6px;width:740px"><img src="/_blob/{i}" width="740" alt="{c}" style="display:block;border:2px solid {INK};border-radius:6px"><figcaption style="font:600 14px/1.35 {FIG};color:#3A2F28">{c}</figcaption></figure>' for i, c in zip(IM, CAP))
    rules = "".join(f'<div style="display:flex;flex-direction:column;gap:4px"><span style="font:800 16px/1.2 {FIG};color:{INK}">{a}</span><span style="font:600 15px/1.45 {FIG};color:#3A2F28">{b}</span></div>' for a, b in RULES)
    rb = "".join(f'<li style="margin:0 0 6px">{x}</li>' for x in ROBLOX)
    html = (HEAD % "Konoha, l'ambiance").replace('lang="en"', 'lang="fr"') + (
        f'<div style="width:{BW}px;height:{BH}px;box-sizing:border-box;padding:44px 52px;background:{PAPER};font-family:{FIG};display:flex;flex-direction:column;gap:22px">'
        f'<div style="display:flex;align-items:baseline;gap:22px"><h1 style="margin:0;font:900 54px/0.95 {BIG};color:{INK}">L\'AMBIANCE DU VILLAGE</h1>'
        f'<span style="font:700 18px/1.3 {FIG};color:#5A4A3A">Ta cible : « Konoha Village · Unreal 5.2 » de Harsh Sharma (youtu.be/pzuVmBXCg3k). Images de la vidéo, pour la direction seulement.</span></div>'
        f'<div style="display:grid;grid-template-columns:repeat(3,740px);gap:18px 22px">{figs}</div>'
        f'<div style="display:flex;gap:40px"><section style="flex:1.6;display:grid;grid-template-columns:1fr 1fr;gap:16px 30px"><h2 style="grid-column:1/-1;margin:0;font:900 26px/1 {BIG};letter-spacing:2px;color:{INK}">CE QUI FAIT L\'AMBIANCE</h2>{rules}</section>'
        f'<section style="flex:1;background:{INK};color:{CREAM};border-radius:12px;padding:20px 22px;align-self:flex-start"><h2 style="margin:0 0 12px;font:900 22px/1 {BIG};letter-spacing:2px;color:{CK}">DANS ROBLOX</h2><ul style="margin:0;padding-left:20px;font:600 15px/1.45 {FIG}">{rb}</ul></section></div>'
        f'</div>') + tail(BW, BH, pins=False)
    write("KK3_Ambiance.dc.html", html)
    return BW, BH
b = board()
cj = os.path.join(ROOT, "canvas.json")
c = json.load(open(cj))
c["boards"]["KK3_Ambiance.dc.html"] = {"x": 0, "y": 1880, "w": b[0], "h": b[1], "title": "L'ambiance du village", "page": "oeuvre"}
if "KK3_Ambiance.dc.html" not in c["order"]: c["order"].append("KK3_Ambiance.dc.html")
json.dump(c, open(cj, "w"), ensure_ascii=False)
print(b)
