#!/usr/bin/env python3
"""(21/12 01 h 12, François: « l'image de la B est mieux, fais minia travaillée »)
The MINATO thumbnail, composed from the real game:
- the background: the take's top view at 8.70 s, the avatar breathing the fire
  down the stretched wire (take MINATO_712);
- Minato bound in the wire, cut out of a still shot on a green wall in Studio
  (take 790, same scene), big in front, white ink outline and shadow;
- his own words « Too slow. » lifted from the game's bubble (take 712, 6.50 s)
  in a bubble of the same paper and ink, pointing at him: the irony;
- the question in the series' blade type (nd_kit.hook3).
    python3 compose_minato.py OUT_9x16.jpg OUT_3x4.jpg
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..'))
import nd_kit as K  # noqa: E402

W, H = 1080, 1920
PAPER = (235, 218, 194)
SCALE = 1.05
INK = (16, 12, 14)


def cover(im, w, h, fy=0.5):
    s = max(w / im.width, h / im.height)
    im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
    x = (im.width - w) // 2
    y = int((im.height - h) * fy)
    return im.crop((x, y, x + w, y + h))


def background():
    bg = Image.open(os.path.join(HERE, 'b_8.70.png')).convert('RGB')
    bg = cover(bg, W, H, 0.0)
    bg = ImageEnhance.Contrast(bg).enhance(1.12)
    bg = ImageEnhance.Color(bg).enhance(1.25)
    a = np.asarray(bg).astype(np.float32)
    # the fire's glow: the hot pixels, blurred wide, added back
    hot = np.clip((a[..., 0] - a[..., 2] - 90) / 80, 0, 1)
    hot_img = Image.fromarray((hot * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(28))
    g = np.asarray(hot_img).astype(np.float32)[..., None] / 255
    a = a + g * np.array([255, 120, 30], np.float32) * 0.55
    # darker towards the bottom (where Minato and the title stand) and at the edges
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    v = 1 - 0.55 * np.clip((yy - 700) / 1100, 0, 1) - 0.35 * (((xx - W / 2) / (W / 2)) ** 2)
    a = a * v[..., None]
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert('RGBA')


def cutout():
    im = Image.open(os.path.join(HERE, 'g_9.05.png')).convert('RGB')
    a = np.asarray(im).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    spill = g - np.maximum(r, b)
    alpha = np.clip(1 - (spill - 30) / 60, 0, 1)  # green wall -> 0
    # despill: no green fringe
    a[..., 1] = np.where(spill > 0, np.maximum(r, b) + spill * 0.15, g)
    # the street's pole at the right edge: not him
    alpha[700:, 566:] = 0
    alpha[:, 574:] = 0
    # keep Minato: the biggest body, then cut off the floor below his hands
    lab, n = ndimage.label(alpha > 0.5)
    if n > 1:
        sizes = ndimage.sum(np.ones_like(alpha), lab, range(1, n + 1))
        keep = 1 + int(np.argmax(sizes))
        alpha = alpha * ndimage.binary_dilation(lab == keep, iterations=2)
    # the street's pole at the right edge, below his arm: not him
    # a bust: his arms run out of the still's edges, so the cut-out fades out
    # under the coils and along the sides instead of ending on a straight edge
    hh, ww = alpha.shape
    ys = np.arange(hh)[:, None].astype(np.float32)
    xs = np.arange(ww)[None, :].astype(np.float32)
    fade = np.clip((900 - ys) / 140, 0, 1)
    side = np.where(ys > 600, np.clip((xs - 12) / 40, 0, 1) * np.clip((572 - xs) / 30, 0, 1), 1.0)
    alpha = alpha * fade * side
    rgba = np.dstack([np.clip(a, 0, 255), alpha * 255]).astype(np.uint8)
    out = Image.fromarray(rgba, 'RGBA')
    s = SCALE
    out = out.resize((round(out.width * s), round(out.height * s)), Image.LANCZOS)
    out = out.filter(ImageFilter.UnsharpMask(radius=2, percent=60, threshold=2))
    return out


def outlined(sprite, ring=12, shadow=26):
    """A white ink ring round the cut-out and a soft dark shadow under it."""
    al = sprite.getchannel('A')
    pad = shadow + 8
    big = Image.new('L', (sprite.width + 2 * pad, sprite.height + 2 * pad), 0)
    big.paste(al, (pad, pad))
    ringm = big.point(lambda v: 255 if v > 150 else int(v * 1.2)).filter(ImageFilter.MaxFilter(ring * 2 + 1))
    sh = big.filter(ImageFilter.MaxFilter(ring * 2 + 1)).filter(ImageFilter.GaussianBlur(shadow))
    layer = Image.new('RGBA', big.size, (0, 0, 0, 0))
    layer.paste(Image.new('RGBA', big.size, (0, 0, 0, 255)), (0, 0), sh.point(lambda v: int(v * 0.8)))
    layer.paste(Image.new('RGBA', big.size, (255, 250, 236, 255)), (0, 0), ringm)
    layer.alpha_composite(sprite, (pad, pad))
    return layer, pad


def bubble(scale=1.2, tail_side='down'):
    src = Image.open(os.path.join(HERE, 's_6.50.png')).convert('RGB')
    words = src.crop((100, 112, 505, 203))
    words = words.resize((round(words.width * scale), round(words.height * scale)), Image.LANCZOS)
    px, py = 34, 24
    bw, bh = words.width + 2 * px, words.height + 2 * py
    tail = 64
    im = Image.new('RGBA', (bw + tail + 24, bh + tail + 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    if tail_side == 'down':
        tx = int(bw * 0.72)
        outer = [(tx - 30, bh), (tx + 30, bh), (tx + 64, bh + tail)]
        inner = [(tx - 21, bh - 2), (tx + 19, bh - 2), (tx + 52, bh + tail - 13)]
    else:  # right
        ty = int(bh * 0.62)
        outer = [(bw, ty - 26), (bw, ty + 26), (bw + tail, ty + 44)]
        inner = [(bw - 2, ty - 17), (bw - 2, ty + 17), (bw + tail - 13, ty + 35)]
    d.polygon(outer, fill=INK)
    d.rounded_rectangle((0, 0, bw + 8, bh + 8), radius=16, fill=INK)
    d.rounded_rectangle((8, 8, bw, bh), radius=12, fill=PAPER)
    d.polygon(inner, fill=PAPER)
    im.paste(words, (8 + px - 4, 8 + py - 4))
    return im.rotate(-4, resample=Image.BICUBIC, expand=True)


def page(w=W, h=H, title_y=110, mx=250, my=800, bx=24, by=760, tail='down', scale=1.25):
    global SCALE
    SCALE = scale
    bg = background()
    if (w, h) != (W, H):
        bg = cover(bg.convert('RGB'), w, h, 0.0).convert('RGBA')
    sprite, pad = outlined(cutout())
    sprite = sprite.rotate(3, resample=Image.BICUBIC, expand=True)
    # the fire's light behind him: an orange halo from his silhouette
    halo_a = sprite.getchannel('A').filter(ImageFilter.MaxFilter(41)).filter(ImageFilter.GaussianBlur(45))
    halo = Image.new('RGBA', sprite.size, (255, 132, 40, 0))
    halo.putalpha(halo_a.point(lambda v: int(v * 0.75)))
    bg.alpha_composite(halo, (mx - pad, my - pad))
    bg.alpha_composite(sprite, (mx - pad, my - pad))
    bub = bubble(tail_side=tail)
    bg.alpha_composite(bub, (bx, by))
    if title_y is not None:
        K.W, K.H = w, h
        title = K.hook3('Can my Roblox avatar beat MINATO?', chakra='Lightning', y=title_y)
        bg.alpha_composite(title)
        K.W, K.H = W, H
    return bg.convert('RGB')


if __name__ == '__main__':
    out9, out34 = sys.argv[1], sys.argv[2]
    page().save(out9, quality=93)
    page(1080, 1440, title_y=70, mx=350, my=545, bx=10, by=860, tail='right', scale=1.0).save(out34, quality=93)
    print(out9, out34)
