#!/usr/bin/env python3
"""A Short's thumbnail as a manga page (CM, 20/12, LOOK UP; François 17 h 13:
« miniature soignée et compréhensible, pas forcément avec des images de la vidéo »).

The page is two or three panels cut on a slant, separated by ink, each one a
still of the real game shot for the thumbnail (landscape, device simulator off:
1744 x 1152 on François's MacBook), a bubble lifted from the game, and the
title in the series' blade type (nd_kit.blade_inked). No frame of the video is
needed: the stills come from a take with fixed lenses (README of the series).

    python3 series_thumb.py SPEC.json OUT.jpg [--size 1080x1920]

SPEC:
{
  "panels": [
    {"src": "top.jpg", "poly": [[0,0],[1080,0],[1080,930],[0,1010]],
     "focus": [700, 560], "zoom": 1.0, "look": {"contrast": 1.12, "color": 1.15}},
    ...
  ],
  "paste": [{"src": "bubble.jpg", "box": [406,16,1336,290], "key": "notsky",
             "at": [540, 120], "scale": 0.62, "panel": 0}],
  "title": {"words": [["LOOK", "cream"], ["UP", "Lightning"]], "size": 210,
            "at": [540, 1010], "angle": 4.2}
}
Coordinates of poly, at: the page's pixels. focus: the source pixel put at the
panel's centre; zoom 1.0 fits the source's height (or width) to the panel's box.
"""
import argparse
import json
import math
import os
import sys

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import nd_kit as K  # noqa: E402

SS = 4  # supersampling of the panel masks


def poly_mask(size, poly, grow=0):
    """An antialiased mask of a polygon; grow < 0 shrinks it by that many pixels
    along every edge, the page's edges too (the ink border): its outline is drawn
    over it in black, twice as wide (a filter would take minutes at this size)."""
    w, h = size
    m = Image.new('L', (w * SS, h * SS), 0)
    d = ImageDraw.Draw(m)
    pts = [(x * SS, y * SS) for x, y in poly]
    d.polygon(pts, fill=255)
    if grow < 0:
        d.line(pts + [pts[0]], fill=0, width=int(-2 * grow * SS), joint='curve')
    return m.resize((w, h), Image.LANCZOS)


def graded(img, look):
    img = ImageEnhance.Contrast(img).enhance(look.get('contrast', 1.12))
    img = ImageEnhance.Color(img).enhance(look.get('color', 1.15))
    img = ImageEnhance.Brightness(img).enhance(look.get('brightness', 1.0))
    return img.filter(ImageFilter.UnsharpMask(radius=2, percent=look.get('sharpen', 60), threshold=2))


def fill_panel(page_size, p):
    src = Image.open(p['src']).convert('RGB')
    xs = [q[0] for q in p['poly']]
    ys = [q[1] for q in p['poly']]
    bx0, by0, bx1, by1 = min(xs), min(ys), max(xs), max(ys)
    bw, bh = bx1 - bx0, by1 - by0
    # the source scale that covers the panel's box, times zoom
    s = max(bw / src.width, bh / src.height) * p.get('zoom', 1.0)
    fx, fy = p.get('focus', [src.width / 2, src.height / 2])
    cw, ch = bw / s, bh / s
    x0 = min(max(fx - cw / 2, 0), src.width - cw)
    y0 = min(max(fy - ch / 2, 0), src.height - ch)
    crop = src.crop((int(x0), int(y0), int(x0 + cw), int(y0 + ch))).resize((bw, bh), Image.LANCZOS)
    crop = graded(crop, p.get('look', {}))
    layer = Image.new('RGB', page_size, K.INK)
    layer.paste(crop, (bx0, by0))
    return layer, (s, x0, y0, bx0, by0)


def keyed(src, box, key):
    """Lift a game element (a bubble) off its background: notsky drops the blue sky."""
    im = Image.open(src).convert('RGB').crop(tuple(box))
    r, g, b = [c.point(lambda v: v) for c in im.split()]
    if key == 'notsky':
        # sky: blue well above red; the bubble is cream, its outline and words black
        sky = ImageChops.subtract(b, r, offset=0).point(lambda v: 255 if v > 28 else 0)
        m = ImageChops.invert(sky).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(3))
        # fill the holes (letters touch the outline only through cream): keep the largest blob
        m = m.filter(ImageFilter.GaussianBlur(0.7))
    else:
        m = Image.new('L', im.size, 255)
    out = im.convert('RGBA')
    out.putalpha(m)
    return out


def title_layer(page_size, t):
    if t.get('hook3'):
        # the clip's own hook, as in the video (small words, the last one big in the chakra's colour)
        layer = K.hook3(t['hook3'], t.get('chakra', 'Lightning'), y=t.get('y', 60))
        return layer.crop((0, 0) + tuple(page_size)) if layer.size != tuple(page_size) else layer
    imgs = []
    for word, colour in t['words']:
        fill = K.CREAM if colour == 'cream' else K.CHAKRA.get(colour, K.GOLD)
        slit = K.CHAKRA.get(t.get('slit', 'Lightning'), K.GOLD) if colour == 'cream' else K.CREAM
        imgs.append(K.blade_inked(word, t.get('size', 210), fill=fill, slit=slit, stroke=t.get('stroke', 16)))
    gap = int(t.get('size', 210) * 0.12)
    w = sum(i.width for i in imgs) + gap * (len(imgs) - 1)
    h = max(i.height for i in imgs)
    row = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    x = 0
    for i in imgs:
        row.alpha_composite(i, (x, h - i.height))
        x += i.width + gap
    if t.get('angle'):
        row = row.rotate(t['angle'], resample=Image.BICUBIC, expand=True)
    row = K.shadowed(row, radius=12, alpha=0.6, offset=(0, 8))
    layer = Image.new('RGBA', page_size, (0, 0, 0, 0))
    cx, cy = t['at']
    layer.alpha_composite(row, (int(cx - row.width / 2), int(cy - row.height / 2)))
    return layer


def page(spec, size):
    W, H = size
    out = Image.new('RGB', size, K.INK)
    border = spec.get('border', 9)
    for p in spec['panels']:
        layer, _ = fill_panel(size, p)
        out.paste(layer, (0, 0), poly_mask(size, p['poly'], grow=-border))
    out = out.convert('RGBA')
    for q in spec.get('paste', []):
        el = keyed(q['src'], q['box'], q.get('key'))
        sc = q.get('scale', 1.0)
        el = el.resize((int(el.width * sc), int(el.height * sc)), Image.LANCZOS)
        if q.get('shadow', True):
            el = K.shadowed(el, radius=8, alpha=0.45, offset=(0, 5))
        cx, cy = q['at']
        clip = Image.new('RGBA', size, (0, 0, 0, 0))
        clip.alpha_composite(el, (int(cx - el.width / 2), int(cy - el.height / 2)))
        if q.get('panel') is not None:  # kept inside its panel
            m = poly_mask(size, spec['panels'][q['panel']]['poly'], grow=-border)
            clip.putalpha(ImageChops.multiply(clip.getchannel('A'), m))
        out.alpha_composite(clip)
    if spec.get('title'):
        out.alpha_composite(title_layer(size, spec['title']))
    return out.convert('RGB')


def main(argv):
    ap = argparse.ArgumentParser()
    ap.add_argument('spec')
    ap.add_argument('out')
    ap.add_argument('--size', default='1080x1920')
    a = ap.parse_args(argv)
    W, H = (int(v) for v in a.size.split('x'))
    spec = json.load(open(a.spec))
    base = os.path.dirname(os.path.abspath(a.spec))
    for p in spec['panels'] + spec.get('paste', []):
        p['src'] = os.path.join(base, p['src'])
    page(spec, (W, H)).save(a.out, quality=93)
    print(a.out)


if __name__ == '__main__':
    main(sys.argv[1:])
