#!/usr/bin/env python3
"""Ninja Duel video kit (CM, 18/12): the on-screen look of every Short, built
from the DESIGN's real resources so a video reads as Ninja Duel in a second.

Source of truth (do not invent another look):
  * palette: Client/InkLogic (INK, CREAM, GOLD, SEAL, the five chakra natures);
  * titles: Big Shoulders Display 900, capitals, cut by a blade (the upper half
    shifted, a slit in the chakra colour); body text: Figtree (DESIGN V2, 18/12);
  * ink: assets/ui/v2 (nd_ink_smear under a title, nd_ink_edge for the wipe,
    nd_ink_band behind the end card, nd_emblem_blades + nd_emblem_spark).

Rules kept here, from François's notes and the CM's lessons:
  * one text at a time, 3 to 7 words, in the upper safe zone (TikTok and
    Shorts cover the bottom fifth and the right edge);
  * the end card appears while the game image still moves (never a frozen
    frame, never a black screen), about 3 s;
  * the wipe is for a motivated cut only (a change of place or of time), never
    between two shots of the same action.

Layers are RGBA PIL images of the full frame (1080 x 1920). `render.py`
composites them over the footage.

    python3 nd_kit.py demo OUT_DIR        # every element on a grey frame, to look at
"""
import math
import os
import sys
from functools import lru_cache

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
ASSETS = os.path.join(GAME, 'assets', 'ui', 'v2')
FONTS = os.environ.get('ND_FONTS', os.path.join(HERE, 'fonts'))
W, H = 1080, 1920

# Client/InkLogic
INK = (20, 16, 17)
CREAM = (242, 237, 228)
GOLD = (227, 181, 102)
SEAL = (184, 32, 42)
CHAKRA = {'Fire': (255, 122, 69), 'Wind': (111, 227, 193), 'Lightning': (185, 168, 255),
          'Earth': (217, 163, 95), 'Water': (91, 176, 255)}
# the prodigy's chakra for an episode's slit (a choice of the CM, from their natures)
PRODIGY = {'Lee': 'Wind', 'Gaara': 'Earth', 'Naruto': 'Wind', 'Neji': 'Water', 'Sasuke': 'Lightning',
           'Kakashi': 'Lightning', 'Itachi': 'Fire', 'Minato': 'Lightning'}

SAFE_TOP = 250        # below the platforms' top bar
TITLE_Y = 330         # the hook's baseline area


def font(name, size):
    files = {'title': 'BigShouldersDisplay-Black.ttf', 'body': 'Figtree-SemiBold.ttf',
             'body_bold': 'Figtree-ExtraBold.ttf'}
    return ImageFont.truetype(os.path.join(FONTS, files[name]), size)


@lru_cache(maxsize=None)
def asset(name):
    return Image.open(os.path.join(ASSETS, name)).convert('RGBA')


def tint(mask_img, color, alpha=1.0):
    """The DESIGN's ink images are white shapes: keep their alpha, paint them."""
    a = mask_img.getchannel('A')
    if alpha < 1:
        a = a.point(lambda v: int(v * alpha))
    out = Image.new('RGBA', mask_img.size, color + (0,))
    out.putalpha(a)
    return out


def blade_title(text, size, color=CREAM, slit=GOLD, shift=None, tracking=2):
    """Big Shoulders 900 in capitals, cut across by a blade: the upper half moves
    right, and the cut shows a thin line of the chakra colour."""
    text = text.upper()
    f = font('title', size)
    shift = shift if shift is not None else max(3, size // 24)
    widths = [f.getbbox(ch)[2] - f.getbbox(ch)[0] if ch != ' ' else size * 0.28 for ch in text]
    tw = int(sum(widths) + tracking * (len(text) - 1)) + 4 * shift
    asc, desc = f.getmetrics()
    th = asc + desc
    glyphs = Image.new('L', (tw, th), 0)
    d = ImageDraw.Draw(glyphs)
    x = 2 * shift
    for ch, wch in zip(text, widths):
        if ch != ' ':
            d.text((x - f.getbbox(ch)[0], 0), ch, font=f, fill=255)
        x += wch + tracking
    bbox = glyphs.getbbox() or (0, 0, tw, th)
    cut = bbox[1] + int((bbox[3] - bbox[1]) * 0.52)
    top = glyphs.crop((0, 0, tw, cut))
    bottom = glyphs.crop((0, cut, tw, th))
    cutmask = Image.new('L', (tw + shift, th), 0)
    cutmask.paste(top, (shift, 0))
    cutmask.paste(bottom, (0, cut))
    out = Image.new('RGBA', cutmask.size, color + (0,))
    out.putalpha(cutmask)
    # the slit: a line of chakra along the cut, inside the letters only
    line = Image.new('L', cutmask.size, 0)
    ImageDraw.Draw(line).rectangle((0, cut - max(1, size // 60), cutmask.size[0], cut + max(1, size // 60)), fill=255)
    letters = cutmask.filter(ImageFilter.MaxFilter(3))
    slit_mask = ImageChops.multiply(line, letters)
    slit_layer = Image.new('RGBA', cutmask.size, slit + (0,))
    slit_layer.putalpha(slit_mask)
    out = Image.alpha_composite(out, slit_layer)
    return out.crop(out.getbbox())


def shadowed(img, radius=10, alpha=0.55, offset=(0, 6)):
    """A soft ink shadow so a cream title stays readable on a bright sky."""
    pad = radius * 3
    canvas = Image.new('RGBA', (img.width + 2 * pad, img.height + 2 * pad), (0, 0, 0, 0))
    sh = tint(img, INK, alpha)
    canvas.alpha_composite(sh, (pad + offset[0], pad + offset[1]))
    canvas = canvas.filter(ImageFilter.GaussianBlur(radius))
    canvas.alpha_composite(img, (pad, pad))
    return canvas


def split_lines(text, max_chars=12):
    """One line up to 12 characters, otherwise two lines as even as possible."""
    words = text.split()
    if len(text) <= max_chars or len(words) < 2:
        return [text]
    best = None
    for i in range(1, len(words)):
        a, b = ' '.join(words[:i]), ' '.join(words[i:])
        score = max(len(a), len(b))
        if best is None or score < best[0]:
            best = (score, [a, b])
    return best[1]


MAX_TEXT_W = int(W * 0.84)   # clear of the platforms' right rail


def hook(text, chakra='Wind', size=None, y=TITLE_Y):
    """The one text of the opening: a blade title (one or two lines) on a
    brush stroke of ink, inside 84 % of the width."""
    layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    lines = split_lines(text)
    size = size or (190 if len(lines) == 1 and len(text) <= 9 else 170)
    slit = CHAKRA.get(chakra, GOLD)
    titles = [blade_title(line, size, slit=slit) for line in lines]
    widest = max(t.width for t in titles)
    if widest > MAX_TEXT_W:
        s = MAX_TEXT_W / widest
        titles = [t.resize((int(t.width * s), int(t.height * s)), Image.LANCZOS) for t in titles]
    gap = int(titles[0].height * 0.18)
    # one brush stroke under each line, a little off-centre like a real brush
    cy = y
    for i, t in enumerate(titles):
        sw, sh = int(t.width * 1.22), int(t.height * 1.5)
        stroke = tint(asset('nd_ink_smear.png').resize((sw, sh), Image.LANCZOS), INK, 0.92)
        if i % 2:
            stroke = stroke.transpose(Image.FLIP_LEFT_RIGHT)
        dx = -int(t.width * 0.04) if i % 2 == 0 else int(t.width * 0.04)
        layer.alpha_composite(stroke, ((W - sw) // 2 + dx, cy + t.height // 2 - sh // 2))
        cy += t.height + gap
    cy = y
    for t in titles:
        ts = shadowed(t, radius=8, alpha=0.5)
        layer.alpha_composite(ts, ((W - ts.width) // 2, cy - (ts.height - t.height) // 2))
        cy += t.height + gap
    return layer


def hook_in(text, chakra, k):
    """The hook's arrival, k from 0 to 1 over 0.2 s: the stroke is brushed in
    from the left, then the title is cut in. At k >= 1 it stands still."""
    full = hook(text, chakra)
    if k >= 1:
        return full
    reveal = Image.new('L', (W, H), 0)
    x = int(W * min(1, k * 1.25))
    ImageDraw.Draw(reveal).rectangle((0, 0, x, H), fill=255)
    out = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    out.paste(full, (0, 0), ImageChops.multiply(full.getchannel('A'), reveal))
    return out


def ink_wipe_mask(k):
    """A transition from one shot to the next, k from 0 to 1 (8 frames is
    enough): a front of ink with the torn edge of nd_ink_edge sweeps across;
    behind it the next shot. Returns the mask of the NEXT shot (L, 255 = next)."""
    edge = asset('nd_ink_edge.png').getchannel('A').resize((300, H), Image.LANCZOS)
    m = Image.new('L', (W, H), 0)
    front = int(-300 + (W + 600) * k)
    if front > 0:
        ImageDraw.Draw(m).rectangle((0, 0, min(W, front), H), fill=255)
    m.paste(edge, (front, 0), edge)
    return m


def ink_wipe_band(k):
    """The ink itself at the front of the wipe (a dark band on the edge)."""
    band = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    edge = asset('nd_ink_edge.png').resize((300, H), Image.LANCZOS)
    front = int(-300 + (W + 600) * k)
    band.alpha_composite(tint(edge, INK, 0.95), (front - 120, 0)) if -300 < front - 120 < W else None
    return band


def ease_out(t):
    t = max(0.0, min(1.0, t))
    return 1 - (1 - t) ** 3


def endcard(t, chakra='Wind', line2='FREE ON ROBLOX', at=0.44):
    """The end card at t seconds after it starts (about 3 s): an ink band, the
    emblem's blades turning into place with the spark in the chakra colour, the
    game's name cut by the blade, and where to play. The footage keeps moving
    under it (darken it by about a third in the edit). `at`: the card's centre
    as a fraction of the height; raise it when the last image's action sits in
    the middle (the emblem never goes above SAFE_TOP)."""
    layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    k = ease_out(t / 0.45)
    band = asset('nd_ink_band.png')
    bw, bh = int(W * 1.5), 760
    band = tint(band.resize((bw, bh), Image.LANCZOS), INK, 0.82 * k)
    cy = max(int(H * at), SAFE_TOP + 330)
    layer.alpha_composite(band, ((W - bw) // 2, cy - bh // 2))
    # the emblem: blades turn 120 degrees into place, the spark pops after them
    blades = tint(asset('nd_emblem_blades.png').resize((300, 300), Image.LANCZOS), CREAM, k)
    blades = blades.rotate(-120 * (1 - k), resample=Image.BICUBIC)
    layer.alpha_composite(blades, ((W - 300) // 2, cy - 330))
    ks = ease_out((t - 0.3) / 0.25)
    if ks > 0:
        s = int(300 * (0.6 + 0.4 * ks))
        spark = tint(asset('nd_emblem_spark.png').resize((s, s), Image.LANCZOS), CHAKRA.get(chakra, GOLD), ks)
        layer.alpha_composite(spark, ((W - s) // 2, cy - 330 + (300 - s) // 2))
    kt = ease_out((t - 0.2) / 0.35)
    if kt > 0:
        title = shadowed(blade_title('NINJA DUEL', 170, slit=GOLD), radius=8, alpha=0.5)
        title.putalpha(title.getchannel('A').point(lambda v: int(v * kt)))
        layer.alpha_composite(title, ((W - title.width) // 2 + int(40 * (1 - kt)), cy + 10))
    kl = ease_out((t - 0.45) / 0.35)
    if kl > 0:
        f = font('body_bold', 54)
        d = Image.new('RGBA', (W, 90), (0, 0, 0, 0))
        dd = ImageDraw.Draw(d)
        tw = dd.textlength(line2, font=f)
        dd.text(((W - tw) / 2, 10), line2, font=f, fill=CREAM + (int(255 * kl),))
        under = tint(asset('nd_ink_underline.png').resize((int(tw * 1.1), 18), Image.LANCZOS), CHAKRA.get(chakra, GOLD), kl)
        layer.alpha_composite(d, (0, cy + 230))
        layer.alpha_composite(under, (int((W - tw * 1.1) / 2), cy + 315))
    return layer


def cta(t, chakra='Wind', line2='FREE ON ROBLOX', y=None, kicker=None):
    """(19/12, the pilot « WATCH THE WALL »: François refused the long dark end
    card) The small call to play over the moving image, at the top: the game's
    name cut by the blade and where to play, no ink band, the footage not
    darkened. Fades in over 0.3 s; `y` its top (under the platforms' top bar)."""
    layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    k = ease_out(t / 0.3)
    if k <= 0:
        return layer
    top = SAFE_TOP + 20 if y is None else int(y)
    if kicker:  # (19/12) the series' promise over the name: what the viewer can do himself
        fk = font('body_bold', 46)
        kimg = Image.new('RGBA', (W, 84), (0, 0, 0, 0))
        dk = ImageDraw.Draw(kimg)
        kw = dk.textlength(kicker, font=fk)
        dk.text(((W - kw) / 2, 8), kicker, font=fk, fill=CHAKRA.get(chakra, GOLD) + (int(255 * k),),
                stroke_width=4, stroke_fill=INK + (int(230 * k),))
        layer.alpha_composite(kimg, (0, top))
        top += 66
    bt = blade_title('NINJA DUEL', 104 if kicker else 120, slit=CHAKRA.get(chakra, GOLD))
    # (19/12, clip 1 over a light wall) an ink outline, as the two lines round it have
    ring = bt.getchannel('A').filter(ImageFilter.MaxFilter(9))
    inked = Image.new('RGBA', bt.size, INK + (0,))
    inked.putalpha(ring.point(lambda v: int(v * 0.9)))
    inked.alpha_composite(bt)
    title = shadowed(inked, radius=8, alpha=0.6)
    title.putalpha(title.getchannel('A').point(lambda v: int(v * k)))
    layer.alpha_composite(title, ((W - title.width) // 2 + int(30 * (1 - k)), top))
    f = font('body_bold', 46)
    d = Image.new('RGBA', (W, 80), (0, 0, 0, 0))
    dd = ImageDraw.Draw(d)
    tw = dd.textlength(line2, font=f)
    dd.text(((W - tw) / 2, 8), line2, font=f, fill=CREAM + (int(255 * k),), stroke_width=3, stroke_fill=INK + (int(220 * k),))
    layer.alpha_composite(d, (0, top + title.height - 6))
    return layer



# --- (19/12 17 h 26, François on clip 1: « peut-être trop de touches, choisir
# une seule ; travaille les typos ») Typography v3 for the series: one font
# family (Big Shoulders) in two weights of size, cream letters with a thick ink
# outline and a soft shadow, the one word that matters in the chakra colour, no
# blade slit (it read as a strike-through), and a single keyboard combo in
# light caps. render.py uses these when the edit says "typo": "v3".

def inked(text, size, fill=CREAM, stroke=None, tracking=3, name='title'):
    """A word in capitals, its letters spaced, a thick ink outline round them."""
    f = font(name, size)
    text = text.upper() if name == 'title' else text
    stroke = stroke if stroke is not None else max(6, size // 14)
    probe = ImageDraw.Draw(Image.new('L', (1, 1)))
    widths = [probe.textlength(ch, font=f) for ch in text]
    tw = int(sum(widths) + tracking * (len(text) - 1)) + 2 * stroke + 8
    asc, desc = f.getmetrics()
    img = Image.new('RGBA', (tw, asc + desc + 2 * stroke + 8), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    x = stroke + 4
    for ch, wch in zip(text, widths):
        d.text((x, stroke + 4), ch, font=f, fill=fill + (255,), stroke_width=stroke, stroke_fill=INK + (255,))
        x += wch + tracking
    return img.crop(img.getbbox())


_BLADE_INKED = {}


def blade_inked(text, size, fill=CREAM, slit=GOLD, stroke=None):
    """(19/12 17 h 33, François: « le titre garde les barres coupées ») the blade
    title (cut across, the upper half shifted, a line of colour in the cut) with
    the thick ink outline of v3. Cached: the call to play asks for it every frame."""
    key = (text, size, fill, slit, stroke)
    if key not in _BLADE_INKED:
        bt = blade_title(text, size, color=fill, slit=slit)
        st = stroke if stroke is not None else max(6, size // 14)
        padded = Image.new('RGBA', (bt.width + 2 * st + 4, bt.height + 2 * st + 4), (0, 0, 0, 0))
        padded.alpha_composite(bt, (st + 2, st + 2))
        a = padded.getchannel('A')
        for _ in range(max(1, st // 4)):  # grow the outline by steps of 4 px (MaxFilter 9)
            a = a.filter(ImageFilter.MaxFilter(9))
        ink = Image.new('RGBA', padded.size, INK + (0,))
        ink.putalpha(a)
        ink.alpha_composite(padded)
        _BLADE_INKED[key] = ink
    return _BLADE_INKED[key]


def hook3(text, chakra='Wind', y=TITLE_Y):
    """The opening order in two sizes: « WATCH THE » small, the place where the
    blow comes from big, in the chakra colour."""
    layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    words = text.split()
    small_txt = ' '.join(words[:-1]) if len(words) > 1 else ''
    big = blade_inked(words[-1], 220, fill=CHAKRA.get(chakra, GOLD), slit=CREAM, stroke=15)
    if big.width > MAX_TEXT_W:
        big = big.resize((MAX_TEXT_W, int(big.height * MAX_TEXT_W / big.width)), Image.LANCZOS)
    cy = int(y)
    if small_txt:
        # (21/12, « CAN MY ROBLOX AVATAR BEAT MINATO? ») a small line wider than
        # the picture goes on two balanced lines instead of running off its edges
        rows = [small_txt]
        first = blade_inked(small_txt, 104, fill=CREAM, slit=CHAKRA.get(chakra, GOLD), stroke=10)
        if first.width > MAX_TEXT_W and len(words) > 2:
            sw = words[:-1]
            best = min(range(1, len(sw)), key=lambda k: abs(len(' '.join(sw[:k])) - len(' '.join(sw[k:]))))
            rows = [' '.join(sw[:best]), ' '.join(sw[best:])]
        for row in rows:
            img = blade_inked(row, 104, fill=CREAM, slit=CHAKRA.get(chakra, GOLD), stroke=10)
            if img.width > MAX_TEXT_W:
                img = img.resize((MAX_TEXT_W, int(img.height * MAX_TEXT_W / img.width)), Image.LANCZOS)
            small = shadowed(img, radius=8, alpha=0.5)
            layer.alpha_composite(small, ((W - small.width) // 2, cy - 24))
            cy += small.height - 60
    bigs = shadowed(big, radius=10, alpha=0.55)
    layer.alpha_composite(bigs, ((W - bigs.width) // 2, cy - 30))
    return layer


_NOTE3 = {}


def note3(t, text, dur=1.2, y=SAFE_TOP + 40, chakra='Wind', hot=None):
    """(20/12 20 h 09, François: « visé 10-12 s avec du contexte ») One short
    line of context for a step of the story (what the power does, the trick),
    near the top, under the platforms' bar: cream capitals in ink, the word
    `hot` in the chakra colour, two lines at most. Pops in 0.12 s, leaves in
    0.15 s. Cached: asked every frame."""
    layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    if t < 0 or t > dur:
        return layer
    key = (text, chakra, hot)
    if key not in _NOTE3:
        lines = split_lines(text.upper(), max_chars=20)
        imgs = []
        for ln in lines:
            words = ln.split()
            parts = [shadowed(inked(w, 88, fill=CHAKRA.get(chakra, GOLD) if hot and w.strip('.,!?:…') == hot.upper() else CREAM,
                                    stroke=10, tracking=3), radius=6, alpha=0.5) for w in words]
            space = 4
            lw = sum(p.width for p in parts) + space * (len(parts) - 1)
            lh = max(p.height for p in parts)
            row = Image.new('RGBA', (lw, lh), (0, 0, 0, 0))
            x = 0
            for p in parts:
                row.alpha_composite(p, (x, (lh - p.height) // 2))
                x += p.width + space
            if row.width > MAX_TEXT_W:
                row = row.resize((MAX_TEXT_W, int(row.height * MAX_TEXT_W / row.width)), Image.LANCZOS)
            imgs.append(row)
        bw = max(i.width for i in imgs)
        bh = sum(i.height for i in imgs) - 40 * (len(imgs) - 1)
        block = Image.new('RGBA', (bw, bh), (0, 0, 0, 0))
        yy = 0
        for i in imgs:
            block.alpha_composite(i, ((bw - i.width) // 2, yy))
            yy += i.height - 40
        _NOTE3[key] = block
    block = _NOTE3[key]
    k_in = ease_out(min(1.0, t / 0.12))
    alpha = k_in * (1.0 if t < dur - 0.15 else max(0.0, (dur - t) / 0.15))
    b = block.copy()
    b.putalpha(b.getchannel('A').point(lambda v: int(v * alpha)))
    layer.alpha_composite(b, ((W - b.width) // 2, int(y) + int(18 * (1 - k_in))))
    return layer


def _cap3(label, size=118, pressed=0.0):
    """A light keyboard cap: cream face, the letter in ink, an ink rim and side."""
    f = font('title', 84 if len(label) <= 2 else 62)
    probe = ImageDraw.Draw(Image.new('RGBA', (1, 1)))
    w = max(size, int(probe.textlength(label, font=f)) + 48)
    side = 12
    img = Image.new('RGBA', (w + 12, size + side + 12), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    drop = int(side * (1 - pressed))
    d.rounded_rectangle((6, 6 + side, 6 + w, 6 + size + side), 22, fill=INK + (255,))  # the side
    top = 6 + (side - drop)
    d.rounded_rectangle((6, top, 6 + w, top + size), 22, fill=CREAM + (255,), outline=INK + (255,), width=6)
    tw = d.textlength(label, font=f)
    asc, desc = f.getmetrics()
    d.text((6 + (w - tw) / 2, top + (size - asc - desc) / 2 + 4), label, font=f, fill=INK)
    return img


def keys3(t, kb, label=None, dur=1.6, y=1250, chakra='Wind'):
    """One keyboard combo, big, the move's name under it in the chakra colour.
    Pops in 0.12 s, the caps go down at 0.1 s, leaves in 0.2 s."""
    layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    if t < 0 or t > dur:
        return layer
    k_in = ease_out(min(1.0, t / 0.12))
    alpha = k_in * (1.0 if t < dur - 0.2 else max(0.0, (dur - t) / 0.2))
    pressed = 1.0 if 0.1 <= t <= 0.45 else 0.0
    parts = []
    for key in kb:
        if key == '+':
            parts.append(('img', shadowed(inked('+', 80, stroke=8), radius=4, alpha=0.4)))
        elif key == '>':
            ch = Image.new('RGBA', (60, 130), (0, 0, 0, 0))
            dc = ImageDraw.Draw(ch)
            dc.line([(14, 34), (44, 64), (14, 94)], fill=INK, width=20, joint='curve')
            dc.line([(14, 34), (44, 64), (14, 94)], fill=CREAM, width=10, joint='curve')
            parts.append(('img', ch))
        else:
            parts.append(('img', _cap3(key, pressed=pressed)))
    gap = 14
    rw = sum(p[1].width for p in parts) + gap * (len(parts) - 1)
    rh = max(p[1].height for p in parts)
    row = Image.new('RGBA', (rw, rh), (0, 0, 0, 0))
    x = 0
    for _, im in parts:
        row.alpha_composite(im, (x, (rh - im.height) // 2))
        x += im.width + gap
    sc = 0.86 + 0.14 * k_in
    row = row.resize((max(1, int(row.width * sc)), max(1, int(row.height * sc))), Image.LANCZOS)
    row.putalpha(row.getchannel('A').point(lambda v: int(v * alpha)))
    layer.alpha_composite(row, ((W - row.width) // 2, int(y)))
    if label:
        lab = shadowed(inked(label, 78, fill=CHAKRA.get(chakra, GOLD), stroke=9, tracking=4), radius=6, alpha=0.5)
        if lab.width > MAX_TEXT_W:
            lab = lab.resize((MAX_TEXT_W, int(lab.height * MAX_TEXT_W / lab.width)), Image.LANCZOS)
        lab.putalpha(lab.getchannel('A').point(lambda v: int(v * alpha)))
        layer.alpha_composite(lab, ((W - lab.width) // 2, int(y) + row.height - 6))
    return layer


def cta3(t, chakra='Wind', line2='FREE ON ROBLOX', y=None, kicker=None):
    """The call to play: the promise small, the game's name big, where to play
    in a pill of the chakra colour, like a button. Fades in over 0.3 s."""
    layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    k = ease_out(t / 0.3)
    if k <= 0:
        return layer
    top = SAFE_TOP + 10 if y is None else int(y)
    parts = []
    if kicker:
        parts.append(shadowed(inked(kicker, 70, stroke=8, tracking=4), radius=6, alpha=0.5))
    parts.append(shadowed(blade_inked('NINJA DUEL', 190, fill=CREAM, slit=CHAKRA.get(chakra, GOLD), stroke=14), radius=10, alpha=0.55))
    f = font('title', 64)
    probe = ImageDraw.Draw(Image.new('RGBA', (1, 1)))
    tw = int(probe.textlength(line2.upper(), font=f)) + 6 * len(line2)
    pill = Image.new('RGBA', (tw + 80, 100), (0, 0, 0, 0))
    dp = ImageDraw.Draw(pill)
    dp.rounded_rectangle((4, 4, tw + 76, 96), 46, fill=CHAKRA.get(chakra, GOLD) + (255,), outline=INK + (255,), width=6)
    x = 40
    for ch in line2.upper():
        dp.text((x, 14), ch, font=f, fill=INK)
        x += probe.textlength(ch, font=f) + 6
    parts.append(shadowed(pill, radius=6, alpha=0.45))
    cy = top
    for i, im in enumerate(parts):
        im = im.copy()
        im.putalpha(im.getchannel('A').point(lambda v: int(v * k)))
        layer.alpha_composite(im, ((W - im.width) // 2 + int(24 * (1 - k)) * (1 if i % 2 else -1), cy))
        cy += im.height - (40 if i < len(parts) - 1 else 0)
    return layer

PAD_COLORS = {'□': (236, 140, 200), '△': (98, 214, 172), '○': (240, 96, 92), '×': (120, 170, 255)}


def _cap(label, size=84, pressed=0.0):
    """One key: a keyboard cap (rounded square, the letter) or a pad face
    button (a disc with its drawn symbol: the fonts have no □ △ ○)."""
    pad = label in PAD_COLORS
    f = font('body_bold', 50 if len(label) <= 2 else 40)
    probe = ImageDraw.Draw(Image.new('RGBA', (1, 1)))
    w = size if pad else max(size, int(probe.textlength(label, font=f)) + 40)
    img = Image.new('RGBA', (w + 8, size + 14), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    drop = int(6 * (1 - pressed))  # the cap's side shows until it is pressed
    box = (4, 4 + (6 - drop), 4 + w, 4 + size + (6 - drop))
    if pad:
        d.ellipse((4, 10, 4 + w, 10 + size), fill=(0, 0, 0, 150))
        d.ellipse(box, fill=INK + (225,), outline=CREAM + (235,), width=3)
        c = PAD_COLORS[label]; cx = (box[0] + box[2]) / 2; cy = (box[1] + box[3]) / 2; r = size * 0.24
        if label == '□':
            d.rectangle((cx - r, cy - r, cx + r, cy + r), outline=c, width=6)
        elif label == '△':
            d.polygon([(cx, cy - r * 1.1), (cx + r * 1.05, cy + r * 0.75), (cx - r * 1.05, cy + r * 0.75)], outline=c, width=6)
        elif label == '○':
            d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=c, width=6)
        else:
            d.line((cx - r, cy - r, cx + r, cy + r), fill=c, width=7); d.line((cx - r, cy + r, cx + r, cy - r), fill=c, width=7)
    else:
        d.rounded_rectangle((4, 10, 4 + w, 10 + size), 16, fill=(0, 0, 0, 150))
        d.rounded_rectangle(box, 16, fill=INK + (225,), outline=CREAM + (235,), width=3)
        tw = d.textlength(label, font=f)
        d.text((box[0] + (w - tw) / 2, box[1] + size * 0.17), label, font=f, fill=CREAM)
    return img


def keys(t, kb, pad=None, label=None, dur=1.6, y=1250, chakra='Wind'):
    """(19/12, François: « intéresser les joueurs au fait qu'ils peuvent
    jouer ») The real keys of the move, at the moment the avatar uses it:
    keyboard caps, then the pad's buttons, the move's name under them. They pop
    in 0.12 s, are pressed at 0.1 s, and leave after `dur` (0.2 s fade). Read
    the keys from Shared/Controls and the kit (Fighters, SealJutsu): never
    invented."""
    layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    if t < 0 or t > dur:
        return layer
    k_in = ease_out(min(1.0, t / 0.12))
    k_out = 1.0 if t < dur - 0.2 else max(0.0, (dur - t) / 0.2)
    alpha = k_in * k_out
    pressed = 1.0 if 0.1 <= t <= 0.45 else 0.0
    plus = font('body_bold', 44)

    def group_parts(group):
        # held keys join with '+'; a '>' token means "then" (the seal jutsu: C + 1 > 2)
        out, prev_key = [], False
        for key in group:
            if key in ('+', '>'):
                out.append(('plus' if key == '+' else 'then', None)); prev_key = False
                continue
            if prev_key:
                out.append(('plus', None))
            out.append(('cap', _cap(key, pressed=pressed))); prev_key = True
        return out

    def draw_row(parts):
        widths = [p[1].width if p[0] == 'cap' else (34 if p[0] == 'plus' else 40 if p[0] == 'then' else 46) for p in parts]
        row = Image.new('RGBA', (sum(widths) + 8 * len(parts), 104), (0, 0, 0, 0))
        d = ImageDraw.Draw(row)
        x = 0
        for (kind, img), w in zip(parts, widths):
            if kind == 'cap':
                row.alpha_composite(img, (x, 0))
            elif kind == 'plus':
                d.text((x + 4, 24), '+', font=plus, fill=CREAM, stroke_width=3, stroke_fill=INK)
            elif kind == 'then':  # a drawn chevron: the fonts have no arrow
                d.line([(x + 10, 30), (x + 28, 48), (x + 10, 66)], fill=CREAM, width=7, joint='curve')
            else:
                d.line((x + 23, 16, x + 23, 82), fill=CREAM + (150,), width=3)
            x += w + 8
        return row

    kb_parts = group_parts(kb)
    pad_parts = group_parts(pad) if pad else []
    one = kb_parts + ([('sep', None)] + pad_parts if pad_parts else [])
    rows = [draw_row(one)]
    if rows[0].width > 900 and pad_parts:  # too wide for one line: the pad under the keyboard
        rows = [draw_row(kb_parts), draw_row(pad_parts)]
    s = 0.86 + 0.14 * k_in
    yy = int(y)
    for row in rows:
        row = row.resize((max(1, int(row.width * s)), max(1, int(row.height * s))), Image.LANCZOS)
        row.putalpha(row.getchannel('A').point(lambda v: int(v * alpha)))
        layer.alpha_composite(row, ((W - row.width) // 2, yy))
        yy += row.height + 6
    y = yy - 112
    if label:
        f = font('body_bold', 42)
        t_img = Image.new('RGBA', (W, 70), (0, 0, 0, 0))
        dd = ImageDraw.Draw(t_img)
        tw = dd.textlength(label, font=f)
        dd.text(((W - tw) / 2, 6), label, font=f, fill=CHAKRA.get(chakra, GOLD) + (int(255 * alpha),),
                stroke_width=4, stroke_fill=INK + (int(230 * alpha),))
        layer.alpha_composite(t_img, (0, int(y) + 112))
    return layer


def episode_tag(series, n, chakra='Wind'):
    """A small series mark (after the hook, never with it): '#1' in an ink
    ring, the series name beside it, top left under the safe zone."""
    layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    ring = tint(asset('nd_ink_ring.png').resize((120, 120), Image.LANCZOS), CHAKRA.get(chakra, GOLD))
    disc = tint(asset('nd_ink_disc.png').resize((112, 112), Image.LANCZOS), INK, 0.85)
    x, y = 60, SAFE_TOP - 40
    layer.alpha_composite(disc, (x + 4, y + 4))
    layer.alpha_composite(ring, (x, y))
    num = blade_title(f'#{n}', 64, slit=CHAKRA.get(chakra, GOLD))
    layer.alpha_composite(num, (x + 60 - num.width // 2, y + 60 - num.height // 2))
    f = font('body_bold', 34)
    d = ImageDraw.Draw(layer)
    d.text((x + 140, y + 38), series.upper(), font=f, fill=CREAM, stroke_width=3, stroke_fill=INK)
    return layer


def cover(background, title, face=None, chakra='Wind', series=None, n=None):
    """The 1080 x 1920 cover (Shorts and TikTok cover frame): a strong frame of
    the episode, the opponent's face from the game (assets/ui/v2/nd_face_*.png)
    in a ring of chakra, and the hook."""
    bg = Image.open(background).convert('RGBA').resize((W, H), Image.LANCZOS)
    out = bg.copy()
    if face:
        fimg = asset(f'nd_face_{face}.png').resize((300, 300), Image.LANCZOS)
        disc = tint(asset('nd_ink_disc.png').resize((330, 330), Image.LANCZOS), INK, 0.9)
        ring = tint(asset('nd_ink_ring.png').resize((350, 350), Image.LANCZOS), CHAKRA.get(chakra, GOLD))
        cx, cy = W - 360, 760
        out.alpha_composite(disc, (cx + 10, cy + 10))
        mask = Image.new('L', (300, 300), 0)
        ImageDraw.Draw(mask).ellipse((0, 0, 299, 299), fill=255)
        fimg.putalpha(ImageChops.multiply(fimg.getchannel('A'), mask))
        out.alpha_composite(fimg, (cx + 25, cy + 25))
        out.alpha_composite(ring, (cx, cy))
    out.alpha_composite(hook(title, chakra))
    if series and n:
        out.alpha_composite(episode_tag(series, n, chakra))
    return out.convert('RGB')


def demo(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    bg = Image.new('RGBA', (W, H), (96, 110, 120, 255))
    hook_l = Image.alpha_composite(bg, hook('Watch the weights', 'Wind'))
    hook_l.convert('RGB').save(os.path.join(out_dir, 'hook.jpg'), quality=90)
    Image.alpha_composite(bg, endcard(3.0, 'Wind')).convert('RGB').save(os.path.join(out_dir, 'endcard.jpg'), quality=90)
    Image.alpha_composite(bg, episode_tag('Naruto scenes', 1, 'Wind')).convert('RGB').save(os.path.join(out_dir, 'tag.jpg'), quality=90)
    print('demo in', out_dir)


if __name__ == '__main__':
    if len(sys.argv) == 3 and sys.argv[1] == 'demo':
        demo(sys.argv[2])
    else:
        sys.exit(__doc__)
