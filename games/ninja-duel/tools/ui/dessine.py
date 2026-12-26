#!/usr/bin/env python3
"""L'interface sans Studio, 3/3 (DEV, 23/12) : dessine une page du vrai code du jeu.

    python3 tools/ui/dessine.py SCENE [--taille 1292x860] [--touch] [--sortie page.png]
    python3 tools/ui/dessine.py --planche planche.jpg duel arbre@749x388t marche ...
    python3 tools/ui/dessine.py --lire duel arbre@749x388t ...

(depuis games/ninja-duel). SCENE seule, sans rien d'autre, liste les scènes. Une
scène suivie de @LARGEURxHAUTEUR choisit l'écran, un « t » à la fin : au doigt, un
« n » : au doigt sur un téléphone à encoche (47 px de plus de chaque côté, comme un
iPhone 14 : la fenêtre du jeu, 749x388, s'y arrête ; seule une feuille
ScreenInsets.None, Client/Glass, va jusqu'au bord).
Pas de corps, pas de rue, pas la police exacte de Roblox (Builder Sans est
remplacée par Figtree, à la largeur des vraies lettres, largeurs.json) : on y voit la
composition, les débordements et les chevauchements d'une page, à toutes les tailles,
en quelques secondes.
(26/12) Les dessins du DESIGN faits en mémoire (Client/Ink) sont dépliés par le vrai code et dessinés ; les
scènes « combat » et « impact » montrent son écran de combat (Client/FightHud) aux valeurs de ses maquettes,
avec les têtes filmées par leur vraie caméra. ND_UI_BARRE=0 enlève les boutons de Roblox pour comparer,
ND_UI_KIT=Leaf change de combattant, ND_UI_CAS=dur|page|ecole montre ce que la maquette ne montre pas.
--lire dit, page par page, les mots trop petits (ligne de moins de 10 px au
doigt, 12 au clavier) et ceux qui se détachent mal de leur fond (moins de 4,5 pour 1 ;
3 pour les grands), les mots qui se chevauchent, puis ceux que les boutons de
Roblox, en haut à gauche, recouvrent (ils passent devant toutes les pages) ; au
doigt, les boutons de moins de 40 px ; les mots restés dans l'ancienne police penchée,
que l'encre (Client/InkSkin) n'a pas reprise (« police ») ; avec l'encoche, les voiles et les bandes qui
prennent toute la largeur du jeu et s'arrêtent net avant le bord (« bord »).
Besoin : skia-python, fonttools, brotli (pip) et npm pour les polices, une fois.
"""
import json, math, os, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CACHE = Path.home() / '.ninja-duel-tools' / 'ui-fonts'
LUNE = Path.home() / '.ninja-duel-tools' / 'lune'
METRICS = Path('/tmp/nd-ui-mesures.json')
FONTS = {'title': ('oswald', 700), 'extrabold': ('figtree', 800), 'bold': ('figtree', 700), 'medium': ('figtree', 500), 'voice': ('comic-neue', 700),
         'inter': ('inter', 700), 'interhalf': ('inter', 600), 'interbody': ('inter', 500)}   # (26/12) la police de lecture du DESIGN


def fonts():
    """Les polices, prises une fois sur npm (licence OFL), et la largeur de leurs lettres."""
    from fontTools.ttLib import TTFont
    from fontTools import merge
    CACHE.mkdir(parents=True, exist_ok=True)
    for name, (family, weight) in FONTS.items():
        out = CACHE / f'{name}.ttf'
        if out.exists():
            continue
        folder = CACHE / family
        if not folder.exists():
            folder.mkdir()
            subprocess.run(['npm', 'pack', f'@fontsource/{family}', '--silent'], cwd=CACHE, check=True, stdout=subprocess.DEVNULL)
            tgz = next(CACHE.glob(f'fontsource-{family}-*.tgz'))
            subprocess.run(['tar', 'xzf', str(tgz), '-C', str(folder), '--strip-components=1'], check=True)
        parts = []
        for k in ('latin', 'latin-ext'):
            f = folder / 'files' / f'{family}-{k}-{weight}-normal.woff2'
            if f.exists():
                t = TTFont(f); t.flavor = None
                p = CACHE / f'_{name}_{k}.ttf'; t.save(p); parts.append(str(p))
        (merge.Merger().merge(parts) if len(parts) > 1 else TTFont(parts[0])).save(out)
    table = {}
    for name in FONTS:
        t = TTFont(CACHE / f'{name}.ttf')
        em = t['head'].unitsPerEm
        line = (t['hhea'].ascent - t['hhea'].descent) / em     # Roblox: TextSize is the line's height
        table[name] = {str(c): t['hmtx'][g][0] / em / line for c, g in t.getBestCmap().items()}
        table[name]['ligne'] = line
    # les vraies largeurs, mesurées dans Studio (GetTextBoundsAsync, 23/12) : une ligne se
    # coupe ici où elle se coupe dans le jeu
    for name, letters in json.loads((Path(__file__).parent / 'largeurs.json').read_text()).items():
        table[name].update({str(ord(c)): w for c, w in letters.items()})
    METRICS.write_text(json.dumps(table))
    return table


NOTCH = 47


def scene(name, w, h, touch, notch=False, env=None):
    out = Path(f'/tmp/nd-ui-{name}-{w}x{h}{"n" if notch else "t" if touch else ""}.json')
    e = dict({'NINJA_ROUND': 'on'}, **os.environ, ND_UI_MESURES=str(METRICS), ND_UI_ENCOCHE=str(NOTCH if notch else 0), **(env or {}))
    r = subprocess.run([str(LUNE), 'run', 'tools/ui/apercu.luau', name, str(w), str(h), 'touch' if touch else 'clavier', str(out)], cwd=ROOT, env=e, capture_output=True, text=True)
    if r.returncode:
        sys.exit((r.stdout + r.stderr)[-1800:])
    for line in r.stdout.splitlines():
        if not line.startswith('écrit'):
            print(line)
    return json.loads(out.read_text())


class Painter:
    def __init__(self, data, table):
        import skia
        self.sk, self.data, self.table = skia, data, table
        self.faces = {n: skia.Typeface.MakeFromFile(str(CACHE / f'{n}.ttf')) for n in FONTS}
        self.sans = skia.Typeface('DejaVu Sans')
        self.files = {}
        for p in (ROOT / 'assets' / 'ui').rglob('*.png'):
            self.files.setdefault(p.stem.lower(), p)
        self.pictures = {}
        self.missing = set()
        self.mute, self.words, self.press = False, [], []

    def color(self, c, a=1.0):
        return self.sk.Color(int(c[0]), int(c[1]), int(c[2]), max(0, min(255, int(a * 255 + .5))))

    def picture(self, ident):
        if ident not in self.pictures and str(ident).startswith('mem:'):
            # (26/12) faite en mémoire par le vrai code (Client/Ink)
            import numpy as np
            w, h, path = self.data['memory'][ident]
            a = np.fromfile(path, np.uint8).reshape(int(h), int(w), 4).copy()
            self.pictures[ident] = self.sk.Image.fromarray(a, colorType=self.sk.ColorType.kRGBA_8888_ColorType)
        if ident not in self.pictures:
            name = self.data['images'].get(ident)
            f = self.files.get(str(name).lower()) if name else None
            self.pictures[ident] = self.sk.Image.open(str(f)) if f else None
            if not f and ident:
                self.missing.add(f'{name or "?"} {ident}')
        return self.pictures[ident]

    def rrect(self, n, grow=0.0):
        r = self.sk.Rect.MakeXYWH(n['x'] - grow, n['y'] - grow, n['w'] + 2 * grow, n['h'] + 2 * grow)
        k = n.get('radius', 0)
        return self.sk.RRect.MakeRectXY(r, k + grow if k else 0, k + grow if k else 0)

    def shade(self, paint, n, base, alpha):
        g = n.get('gradient')
        if not g:
            return
        sk = self.sk
        ang = math.radians(g['rot'])
        ox, oy = g.get('off') or (0, 0)
        cx, cy = n['x'] + n['w'] * (.5 + ox), n['y'] + n['h'] * (.5 + oy)
        hx, hy = math.cos(ang) * n['w'] / 2, math.sin(ang) * n['h'] / 2
        stops = sorted({k[0] for k in g['c']} | {k[0] for k in g['a']})

        def at(keys, t):
            for a, b in zip(keys, keys[1:]):
                if a[0] <= t <= b[0]:
                    f = (t - a[0]) / max(1e-6, b[0] - a[0])
                    if isinstance(a[1], list):
                        return [a[1][i] + (b[1][i] - a[1][i]) * f for i in range(3)]
                    return a[1] + (b[1] - a[1]) * f
            return keys[-1][1]
        cols = []
        for t in stops:
            c, a = at(g['c'], t), at(g['a'], t)
            cols.append(self.color([base[i] * c[i] / 255 for i in range(3)], a * alpha))
        paint.setShader(sk.GradientShader.MakeLinear([sk.Point(cx - hx, cy - hy), sk.Point(cx + hx, cy + hy)], cols, stops))

    def draw(self, c, n, alpha=1.0):
        sk = self.sk
        c.save()
        if n['rot']:
            c.rotate(n['rot'], n['x'] + n['w'] / 2, n['y'] + n['h'] / 2)
        if n.get('group') is not None and n['group'] < 1:
            c.saveLayerAlpha(None, max(0, int(n['group'] * 255)))
        if self.mute and n['class'] in ('TextButton', 'ImageButton') and n['w'] > 1 and n['h'] > 1:
            r = c.getTotalMatrix().mapRect(sk.Rect.MakeXYWH(n['x'], n['y'], n['w'], n['h'])); seen = c.getDeviceClipBounds()
            if min(r.right(), seen.right()) - max(r.left(), seen.left()) > r.width() * .6 and min(r.bottom(), seen.bottom()) - max(r.top(), seen.top()) > r.height() * .6:
                self.press.append((n['name'], ' '.join((n.get('text') or {}).get('lines') or []), n['w'], n['h'], (r.left(), r.top(), r.right(), r.bottom())))
        if n['bga'] > .004 and n['w'] > 0 and n['h'] > 0:
            p = sk.Paint(AntiAlias=True, Color=self.color(n['bg'], n['bga']))
            self.shade(p, n, n['bg'], n['bga'])
            c.drawRRect(self.rrect(n), p)
            if self.mute and n['bga'] > .93 and not n.get('gradient') and self.words and c.getTotalMatrix().isScaleTranslate():
                # une page pleine posée dessus cache les mots d'avant
                r = c.getTotalMatrix().mapRect(sk.Rect.MakeXYWH(n['x'], n['y'], n['w'], n['h']))
                self.press = [b for b in self.press if b[4] == (r.left(), r.top(), r.right(), r.bottom()) or not (r.left() <= b[4][0] + 1 and r.top() <= b[4][1] + 1 and r.right() >= b[4][2] - 1 and r.bottom() >= b[4][3] - 1)]
                self.words = [m for m in self.words if not (r.left() <= m['boite'][0] + 1 and r.top() <= m['boite'][1] + 1 and r.right() >= m['boite'][2] - 1 and r.bottom() >= m['boite'][3] - 1)]
        for s in n['strokes']:
            if s['border']:
                p = sk.Paint(AntiAlias=True, Color=self.color(s['c'], s['a']), Style=sk.Paint.kStroke_Style, StrokeWidth=s['t'])
                c.drawRRect(self.rrect(n, s['t'] / 2), p)
        if n.get('image'):
            # (26/12) un dégradé posé sur une image la teinte et l'efface, comme dans le jeu
            if n.get('gradient'):
                c.saveLayer()
            self.image(c, n)
            if n.get('gradient'):
                p = sk.Paint(BlendMode=sk.BlendMode.kModulate); self.shade(p, n, [255, 255, 255], 1)
                c.drawRect(sk.Rect.MakeXYWH(n['x'], n['y'], n['w'], n['h']), p)
                c.restore()
        if n.get('viewport'):
            self.body(c, n)
        if n.get('text'):
            self.text(c, n)
        clip = n['clip'] and not n['rot']
        if clip:
            c.save()
            c.clipRRect(self.rrect(n), True) if n.get('radius') and n['class'] == 'CanvasGroup' else c.clipRect(sk.Rect.MakeXYWH(n['x'], n['y'], n['w'], n['h']))
        for k in n['kids']:
            self.draw(c, k)
        if clip:
            c.restore()
        s = n.get('scroll')
        if s and s['ch'] > n['h'] + 1 and s['th'] > 0:
            k = n['h'] / s['ch']
            p = sk.Paint(AntiAlias=True, Color=self.color(s['c'], s['a']))
            c.drawRoundRect(sk.Rect.MakeXYWH(n['x'] + n['w'] - s['th'], n['y'] + s['at'] * k, s['th'], n['h'] * k), s['th'] / 2, s['th'] / 2, p)
        if n.get('group') is not None and n['group'] < 1:
            c.restore()
        c.restore()

    def image(self, c, n):
        sk, i = self.sk, n['image']
        if i['a'] <= .004 or not i['id']:
            return
        im = self.picture(i['id'])
        r = sk.Rect.MakeXYWH(n['x'], n['y'], n['w'], n['h'])
        if im is None:
            p = sk.Paint(AntiAlias=True, Color=self.color(i['c'], i['a'] * .35), Style=sk.Paint.kStroke_Style, StrokeWidth=1.5)
            c.drawOval(sk.Rect.MakeXYWH(n['x'] + n['w'] * .15, n['y'] + n['h'] * .15, n['w'] * .7, n['h'] * .7), p)
            return
        p = sk.Paint(AntiAlias=True, Alphaf=i['a'])
        if i['c'] != [255, 255, 255]:
            p.setColorFilter(sk.ColorFilters.Blend(self.color(i['c']), sk.BlendMode.kModulate))
        o = sk.SamplingOptions(sk.FilterMode.kLinear, sk.MipmapMode.kLinear)
        iw, ih = im.width(), im.height()
        if n.get('radius'):
            c.save(); c.clipRRect(self.rrect(n), True)
        if i['mode'] == 'Fit':
            k = min(n['w'] / iw, n['h'] / ih)
            r = sk.Rect.MakeXYWH(n['x'] + (n['w'] - iw * k) / 2, n['y'] + (n['h'] - ih * k) / 2, iw * k, ih * k)
            c.drawImageRect(im, r, o, p)
        elif i['mode'] == 'Crop':
            k = max(n['w'] / iw, n['h'] / ih)
            c.save(); c.clipRect(r)
            c.drawImageRect(im, sk.Rect.MakeXYWH(n['x'] + (n['w'] - iw * k) / 2, n['y'] + (n['h'] - ih * k) / 2, iw * k, ih * k), o, p)
            c.restore()
        elif i['mode'] == 'Slice' and i['slice'][2] > 0:
            x0, y0, x1, y1 = i['slice']; k = i['ss'] or 1
            xs, ys = [0, x0, x1, iw], [0, y0, y1, ih]
            L, T, R, B = x0 * k, y0 * k, (iw - x1) * k, (ih - y1) * k
            f = min(1, n['w'] / max(1, L + R), n['h'] / max(1, T + B)); L, T, R, B = L * f, T * f, R * f, B * f
            X = [n['x'], n['x'] + L, n['x'] + n['w'] - R, n['x'] + n['w']]; Y = [n['y'], n['y'] + T, n['y'] + n['h'] - B, n['y'] + n['h']]
            for a in range(3):
                for b in range(3):
                    if X[a + 1] > X[a] and Y[b + 1] > Y[b] and xs[a + 1] > xs[a] and ys[b + 1] > ys[b]:
                        c.drawImageRect(im, sk.Rect(xs[a], ys[b], xs[a + 1], ys[b + 1]), sk.Rect(X[a], Y[b], X[a + 1], Y[b + 1]), o, p)
        elif i['mode'] == 'Tile':
            tw, th = max(2, i['tile'][0]), max(2, i['tile'][1])
            c.save(); c.clipRect(r)
            y = n['y']
            while y < n['y'] + n['h']:
                x = n['x']
                while x < n['x'] + n['w']:
                    c.drawImageRect(im, sk.Rect.MakeXYWH(x, y, tw, th), o, p); x += tw
                y += th
            c.restore()
        else:
            ox, oy, rw, rh = i['rect']
            if rw < 0:   # (26/12) une largeur négative : l'image lue de droite à gauche
                c.save(); c.translate(2 * r.centerX(), 0); c.scale(-1, 1)
                c.drawImageRect(im, sk.Rect.MakeXYWH(ox + rw, oy, -rw, rh), r, o, p)
                c.restore()
            else:
                src = sk.Rect.MakeXYWH(ox, oy, rw, rh) if rw > 0 else sk.Rect.MakeWH(iw, ih)
                c.drawImageRect(im, src, r, o, p)
        if n.get('radius'):
            c.restore()

    def body(self, c, n):
        """Un corps debout, gris : la place que prend l'avatar, rien de plus."""
        sk = self.sk
        gone = n.get('efface') or 0
        if gone >= .98:
            return
        if gone > .004:
            c.saveLayerAlpha(None, int(255 * (1 - gone)))
        if n.get('world'):
            self.world(c, n)
            if gone > .004:
                c.restore()
            return
        h = min(n['h'] * .86, n['w'] * 1.9); x, y = n['x'] + n['w'] / 2, n['y'] + (n['h'] - h) / 2
        p = sk.Paint(AntiAlias=True, Color=sk.Color(150, 142, 134, 150))
        for a, b, w, k in ((0, .0, .2, .19), (0, .21, .3, .3), (-.21, .21, .1, .3), (.21, .21, .1, .3), (-.085, .53, .13, .42), (.085, .53, .13, .42)):
            c.drawRoundRect(sk.Rect.MakeXYWH(x + (a - w / 2) * h, y + b * h, w * h, k * h), h * .02, h * .02, p)
        if gone > .004:
            c.restore()

    def world(self, c, n):
        """(26/12) Les pièces filmées par une case, en boîtes, par sa vraie caméra (Client/FaceCam)."""
        import numpy as np
        sk, w = self.sk, n['world']

        def frame(v):
            return np.array(v[:3], float), np.array(v[3:], float).reshape(3, 3)
        eye, turn = frame(w['cam'])
        tan = math.tan(math.radians(w['fov']) / 2)
        sides = []
        for p in w['parts']:
            at, rot = frame(p['cf'])
            half = np.array(p['s'], float) / 2
            for axis in range(3):
                for sign in (-1, 1):
                    a, b = [i for i in range(3) if i != axis]
                    quad = []
                    for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                        q = np.zeros(3); q[axis] = sign; q[a] = u; q[b] = v
                        quad.append(turn.T @ (at + rot @ (q * half) - eye))
                    out = turn.T @ (rot[:, axis] * sign)
                    mid = sum(quad) / 4
                    if out @ mid >= 0 or any(q[2] > -.05 for q in quad):
                        continue
                    pts = [(n['x'] + n['w'] * (.5 + .5 * (q[0] / -q[2]) / (tan * n['w'] / n['h'])), n['y'] + n['h'] * (.5 - .5 * (q[1] / -q[2]) / tan)) for q in quad]
                    light = .72 + .28 * max(0, float(out @ np.array([-.3, .56, .77])))
                    sides.append((float(np.linalg.norm(mid)), pts, [v * light for v in p['c']]))
        c.save(); c.clipRect(sk.Rect.MakeXYWH(n['x'], n['y'], n['w'], n['h']))
        if n.get('gradient'):
            c.saveLayer()
        for _, pts, col in sorted(sides, key=lambda s: -s[0]):
            path = sk.Path(); path.moveTo(*pts[0])
            for q in pts[1:]:
                path.lineTo(*q)
            path.close()
            c.drawPath(path, sk.Paint(AntiAlias=True, Color=self.color(col)))
        if n.get('gradient'):
            p = sk.Paint(BlendMode=sk.BlendMode.kDstIn); self.shade(p, n, [255, 255, 255], 1)
            c.drawRect(sk.Rect.MakeXYWH(n['x'], n['y'], n['w'], n['h']), p)
            c.restore()
        c.restore()

    def runs(self, line, t):
        """Le texte riche : les couleurs, les gras sont ignorés."""
        return [(line, t['c'])]

    def text(self, c, n):
        sk, t = self.sk, n['text']
        if t['a'] <= .004 or not any(t['lines']):
            return
        if self.mute:
            self.note(c, n)
            return
        em = t['size'] / self.table[t['font']]['ligne']
        f = sk.Font(self.faces[t['font']], em); f.setSubpixel(True); f.setEdging(sk.Font.Edging.kAntiAlias)
        m = f.getMetrics()
        lh = t['size'] * t['lh']; total = lh * len(t['lines'])
        X, Y, W, H = n['x'] + t['l'], n['y'] + t['t'], n['w'] - t['l'] - t['r'], n['h'] - t['t'] - t['b']
        y = {'Top': Y, 'Center': Y + (H - total) / 2, 'Bottom': Y + H - total}[t['ay']]
        spans = None
        if t.get('rich'):
            rich = re.sub(r'color="#([0-9A-Fa-f]{2})([0-9A-Fa-f]{2})([0-9A-Fa-f]{2})"', lambda m: 'color="rgb(%d,%d,%d)"' % tuple(int(v, 16) for v in m.groups()), t['rich'].replace('<br/>', '\n'))
            spans = re.findall(r'<font color="rgb\((\d+),\s*(\d+),\s*(\d+)\)">(.*?)</font>|<[^>]+>|([^<]+)', rich)
        for line in t['lines']:
            w = sum(self.width(ch, t['font'], t['size'], f) for ch in line)
            x = {'Left': X, 'Center': X + (W - w) / 2, 'Right': X + W - w}[t['ax']]
            base = y + (lh - (m.fDescent - m.fAscent)) / 2 - m.fAscent
            for s in n['strokes']:
                if not s['border']:
                    self.line(c, line, x, base, t, f, sk.Paint(AntiAlias=True, Color=self.color(s['c'], s['a'] * t['a']), Style=sk.Paint.kStroke_Style, StrokeWidth=s['t'] * 2, StrokeJoin=sk.Paint.kRound_Join))
            p = sk.Paint(AntiAlias=True, Color=self.color(t['c'], t['a']))
            self.shade(p, n, t['c'], t['a'])
            self.line(c, line, x, base, t, f, p, spans)
            y += lh

    def note(self, c, n):
        """Où tombe un texte sur l'écran, sa taille et ses couleurs (pour --lire)."""
        t = n['text']; f = None
        lh = t['size'] * t['lh']; total = lh * len(t['lines'])
        X, Y, W, H = n['x'] + t['l'], n['y'] + t['t'], n['w'] - t['l'] - t['r'], n['h'] - t['t'] - t['b']
        y = {'Top': Y, 'Center': Y + (H - total) / 2, 'Bottom': Y + H - total}[t['ay']]
        w = max(sum(self.width(ch, t['font'], t['size'], f) for ch in line) for line in t['lines'])
        x = {'Left': X, 'Center': X + (W - w) / 2, 'Right': X + W - w}[t['ax']]
        box = c.getTotalMatrix().mapRect(self.sk.Rect.MakeXYWH(x, y, w, total))
        seen = c.getDeviceClipBounds()
        out = self.sk.Rect(max(box.left(), seen.left()), max(box.top(), seen.top()), min(box.right(), seen.right()), min(box.bottom(), seen.bottom()))
        if out.width() <= 1 or out.height() <= box.height() * .4:
            return
        edge = [s for s in n['strokes'] if not s['border'] and s['a'] > .4 and s['t'] >= .8]
        self.words.append({'vieille': t.get('old'), 'mot': ' '.join(t['lines']), 'manque': total - H, 'boite': (out.left(), out.top(), out.right(), out.bottom()), 'taille': t['size'], 'c': t['c'], 'a': t['a'], 'bord': edge[0]['c'] if edge else None})

    def read(self):
        """Les défauts de lecture d'une page : [(quoi, mesure, mot)]."""
        self.mute, self.words, self.press = True, [], []
        ground = self.page().toarray()[:, :, :3][:, :, ::-1]     # sans les mots
        self.mute = False
        touch = self.data.get('touch')
        least = 10 if touch else 12

        def light(c):
            v = [(x / 255) / 12.92 if x / 255 <= .04045 else ((x / 255 + .055) / 1.055) ** 2.4 for x in c]
            return .2126 * v[0] + .7152 * v[1] + .0722 * v[2]

        def ratio(a, b):
            a, b = sorted((light(a), light(b)))
            return (b + .05) / (a + .05)
        import numpy as np
        out = []
        for m in self.words:
            x0, y0, x1, y1 = (int(round(v)) for v in m['boite'])
            part = ground[max(0, y0):max(y0 + 1, y1), max(0, x0):max(x0 + 1, x1)].reshape(-1, 3)
            if not len(part):
                continue
            back = np.median(part, axis=0)
            ink = [m['a'] * m['c'][i] + (1 - m['a']) * back[i] for i in range(3)]
            k = ratio(ink, back)
            if m['bord']:
                k = max(k, ratio(ink, m['bord']))
            m['k'] = k
            if m['vieille']:
                out.append(('police', 0, m['mot']))
            if m['taille'] < least:
                out.append(('petit', round(m['taille'], 1), m['mot']))
            # (Roblox ne montre pas une ligne plus haute que son étiquette, ou n'en
            # montre que le premier morceau : vu dans Studio sur la carte)
            if m['manque'] > max(1, m['taille'] * .08):
                out.append(('coupé', round(m['manque'], 1), m['mot']))
            if k < (3 if m['taille'] >= 24 else 4.5) and m['a'] > .25:
                out.append(('pâle', round(k, 1), m['mot']))
        if touch:
            for name, word, w, h, _ in self.press:
                if min(w, h) < 40:
                    out.append(('doigt', round(min(w, h)), word or name))
        for m in self.words:
            x0, y0, x1, y1 = m['boite']
            for x, y, w, h in self.buttons():
                if min(x1, x + w) - max(x0, x) > 3 and min(y1, y + h) - max(y0, y) > 3:
                    out.append(('caché', 0, m['mot'])); break
        if self.data.get('notch'):
            out += [('bord', h, name) for h, name in self.ends()]
        for i, a in enumerate(self.words):
            for b in self.words[i + 1:]:
                A, B = a['boite'], b['boite']
                w = min(A[2], B[2]) - max(A[0], B[0]); h = min(A[3], B[3]) - max(A[1], B[1])
                small = min((A[2] - A[0]) * (A[3] - A[1]), (B[2] - B[0]) * (B[3] - B[1]))
                if w > 2 and h > min(a['taille'], b['taille']) * .4 and w * h > small * .08 and a['mot'] != b['mot']:
                    out.append(('dessus', round(w * h / small, 2), a['mot'] + '  ×  ' + b['mot']))
        return out

    def width(self, ch, font, size, f):
        return self.table[font].get(str(ord(ch)), self.table[font].get('110', .5)) * size * (1.04 if size < 16 else 1)

    def line(self, c, line, x, y, t, f, paint, spans=None):
        sk = self.sk
        other = sk.Font(self.sans, f.getSize() * .86)
        colors = None
        if spans:
            colors, flat = [], ''
            for r, g, b, inner, free in spans:
                s = re.sub('<[^>]+>', '', inner) if inner else free
                colors += [(int(r), int(g), int(b)) if inner else None] * len(s); flat += s
            at = flat.find(line)
            colors = colors[at:at + len(line)] if at >= 0 else None
        for i, ch in enumerate(line):
            known = str(ord(ch)) in self.table[t['font']]
            if ch != ' ':
                p = paint
                if colors and i < len(colors) and colors[i]:
                    p = sk.Paint(paint); p.setColor(self.color(colors[i], t['a']))
                c.drawString(ch, x, y, f if known else other, p)
            x += self.width(ch, t['font'], t['size'], f)

    def page(self):
        sk, d = self.sk, self.data
        notch = d.get('notch') or 0
        s = sk.Surface(d['w'] + 2 * notch, d['h']); c = s.getCanvas()
        # la rue derrière : un ciel, un sol clair (le cas le plus dur pour un texte)
        g = sk.GradientShader.MakeLinear([sk.Point(0, 0), sk.Point(0, d['h'])], [sk.Color(126, 190, 208), sk.Color(196, 190, 170), sk.Color(206, 186, 152), sk.Color(168, 148, 118)], [0, .38, .42, 1])
        c.drawPaint(sk.Paint(Shader=g))
        # (26/12) ND_UI_FOND : une vraie capture du jeu derrière la page, à la place de la rue peinte
        if os.environ.get('ND_UI_FOND'):
            im = sk.Image.open(os.environ['ND_UI_FOND'])
            W, H = d['w'] + 2 * notch, d['h']
            k = max(W / im.width(), H / im.height())
            c.drawImageRect(im, sk.Rect.MakeXYWH((W - im.width() * k) / 2, (H - im.height() * k) / 2, im.width() * k, im.height() * k), sk.SamplingOptions(sk.FilterMode.kLinear, sk.MipmapMode.kLinear), sk.Paint())
        c.translate(notch, 0)
        for scr in d['screens']:
            for k in scr['kids']:
                if notch and not scr.get('glass'):
                    # Roblox étend jusqu'au bord le fond d'une page posée à même la feuille
                    # et qui la remplit (FullscreenExtension) ; rien d'autre
                    if self.full(k) and k['bga'] > .004:
                        c.drawRect(sk.Rect.MakeXYWH(-notch, 0, d['w'] + 2 * notch, d['h']), sk.Paint(Color=self.color(k['bg'], k['bga'])))
                        k = dict(k, bga=0)
                    c.save(); c.clipRect(sk.Rect.MakeWH(d['w'], d['h']))
                    self.draw(c, k)
                    c.restore()
                else:
                    self.draw(c, k)
        if not self.mute:
            for x, y, w, h in self.buttons():
                c.drawRoundRect(sk.Rect.MakeXYWH(x, y, w, h), h / 2, h / 2, sk.Paint(AntiAlias=True, Color=sk.Color(18, 18, 21, 215)))
                c.drawRoundRect(sk.Rect.MakeXYWH(x + w * .32, y + h * .32, w * .36, h * .36), 3, 3, sk.Paint(AntiAlias=True, Color=sk.Color(247, 247, 248), Style=sk.Paint.kStroke_Style, StrokeWidth=2.5))
        return s.makeImageSnapshot()

    def full(self, n):
        return abs(n['x']) < .5 and abs(n['y']) < .5 and n['w'] >= self.data['w'] - .5 and n['h'] >= self.data['h'] - .5

    def ends(self):
        """Les voiles et les bandes qui s'arrêtent à l'encoche : [(hauteur, nom)]."""
        out, W, notch = [], self.data['w'], self.data.get('notch') or 0
        twins = []

        def glass(n):
            if n['bga'] > .1 and n['w'] >= W + 2 * notch - .5:
                twins.append((n['y'], n['h']))
            for k in n['kids']:
                glass(k)
        for scr in self.data['screens']:
            if scr.get('glass'):
                for k in scr['kids']:
                    glass(k)

        def walk(n, top, alpha):
            alpha *= n['group'] if n.get('group') is not None else 1
            if n['name'] != 'Shadow' and n['bga'] * alpha > .1 and n['h'] >= 4 and n['x'] <= .5 and n['x'] + n['w'] >= W - .5 and not (top and self.full(n)) \
                    and not any(abs(y - n['y']) < 1 and abs(h - n['h']) < 1 for y, h in twins):
                out.append((round(n['h']), n['name']))
            for k in n['kids']:
                walk(k, False, alpha)
        for scr in self.data['screens']:
            if not scr.get('glass'):
                for k in scr['kids']:
                    walk(k, True, 1)
        return out

    def buttons(self):
        """Les boutons de Roblox (GuiService.TopbarInset), hors du jeu, devant lui."""
        bar = self.data.get('bar') or [0, 0]
        n = max(0, int((bar[0] + 4) // 52))
        return [(8 + i * 48, 7, 44, 44) for i in range(n)]


def parse(word):
    m = re.match(r'^([a-z]+)(?:@(\d+)x(\d+)([tn]?))?$', word)
    if not m:
        sys.exit(f'scène illisible : {word}')
    return m[1], int(m[2] or 1292), int(m[3] or 860), bool(m[4]), m[4] == 'n'


def main():
    a = sys.argv[1:]
    if not a:
        r = subprocess.run([str(LUNE), 'run', 'tools/ui/apercu.luau'], cwd=ROOT, capture_output=True, text=True)
        print(__doc__); print(r.stdout); return
    table = fonts()
    import skia
    if a[0] == '--lire':
        total = 0
        for w in a[1:]:
            name, wide, high, touch, notch = parse(w)
            data = scene(name, wide, high, touch, notch); data['touch'] = touch
            same = {}
            for what, size, word in Painter(data, table).read():
                same.setdefault((what, size), []).append(word)
            for (what, size), said in sorted(same.items()):
                total += len(said)
                print(f'{w:20} {what:6} {size:>5} ×{len(said):<3}', ' | '.join(dict.fromkeys(v[:60] for v in said))[:150])
        print(f'{total} à regarder'); return
    if a[0] == '--planche':
        out, words = a[1], a[2:]
        ims = []
        for w in words:
            p = Painter(scene(*parse(w)), table); ims.append((w, p.page()))
            if p.missing:
                print(w, 'images sans fichier :', len(p.missing))
        W = 960; cols = 1 if len(ims) == 1 else 2
        hs = [int(i.height() * W / i.width()) for _, i in ims]
        rows = [max(hs[k:k + cols]) for k in range(0, len(ims), cols)]
        s = skia.Surface(W * cols, sum(rows)); c = s.getCanvas(); y = 0
        f = skia.Font(skia.Typeface.MakeFromFile(str(CACHE / 'bold.ttf')), 17)
        for k, (w, im) in enumerate(ims):
            x = (k % cols) * W
            c.drawImageRect(im, skia.Rect.MakeXYWH(x, y, W, hs[k]), skia.SamplingOptions(skia.FilterMode.kLinear, skia.MipmapMode.kLinear))
            c.drawString(w, x + 8, y + hs[k] - 8, f, skia.Paint(AntiAlias=True, Color=skia.Color(255, 255, 0)))
            if k % cols == cols - 1:
                y += rows[k // cols]
        s.makeImageSnapshot().save(out, skia.kJPEG if out.endswith('jpg') else skia.kPNG); print(out); return
    name, w, h, touch, notch = parse(a[0]); out = f'/tmp/nd-ui-{name}.png'
    if '--taille' in a:
        w, h = map(int, a[a.index('--taille') + 1].split('x'))
    touch = touch or '--touch' in a
    if '--sortie' in a:
        out = a[a.index('--sortie') + 1]
    p = Painter(scene(name, w, h, touch, notch), table)
    p.page().save(out, skia.kPNG); print(out)
    for m in sorted(p.missing):
        print('  sans fichier :', m)


if __name__ == '__main__':
    main()
