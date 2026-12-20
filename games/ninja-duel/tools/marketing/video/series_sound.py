"""(19/12 21 h, CM) The synth of video.py (taiko, impact, whoosh, zap, the
taiko pulse), alone: video.py needs the old episode modules (fx)."""
import numpy as np

SR = 44100


def env(n, a=0.002, d=0.3):
    t = np.arange(n) / SR
    return np.minimum(1, t / a) * np.exp(-t / d)


def taiko(dur=0.6, f=70):
    n = int(SR * dur)
    t = np.arange(n) / SR
    f_t = f * (1 + 1.2 * np.exp(-t * 30))
    s = np.sin(2 * np.pi * np.cumsum(f_t) / SR) * env(n, 0.001, 0.18)
    s += np.random.randn(n) * env(n, 0.001, 0.02) * 0.4
    return s


def impact(dur=1.2):
    n = int(SR * dur)
    t = np.arange(n) / SR
    boom = np.sin(2 * np.pi * np.cumsum(45 * (1 + 2 * np.exp(-t * 18))) / SR) * env(n, 0.001, 0.4)
    noise = np.random.randn(n)
    noise = np.convolve(noise, np.ones(8) / 8, "same") * env(n, 0.001, 0.12)
    return boom * 0.9 + noise * 0.7


def whoosh(dur=0.45, up=True):
    n = int(SR * dur)
    noise = np.random.randn(n)
    out = np.zeros(n)
    k = 1
    for i in range(0, n, 512):
        frac = i / n
        k = int(2 + (30 * (1 - frac) if up else 30 * frac))
        seg = noise[i:i + 512]
        out[i:i + 512] = np.convolve(seg, np.ones(k) / k, "same")
    shape = np.sin(np.linspace(0, np.pi, n)) ** 2
    return out * shape * 1.4


def zap(dur=0.5):
    n = int(SR * dur)
    t = np.arange(n) / SR
    s = np.sign(np.sin(2 * np.pi * (900 + 400 * np.sin(t * 80)) * t)) * 0.3 + np.random.randn(n) * 0.5
    return s * env(n, 0.002, 0.15) * (0.6 + 0.4 * (np.random.rand(n) > 0.5))


def ting(dur=0.7, f=2400):
    """(21/12, MINATO) the wire: a thin steel ring, two partials that fade."""
    n = int(SR * dur)
    t = np.arange(n) / SR
    s = np.sin(2 * np.pi * f * t) * 0.5 + np.sin(2 * np.pi * f * 2.76 * t) * 0.25 + np.sin(2 * np.pi * f * 0.5 * t) * 0.2
    return s * env(n, 0.001, 0.22)


def heartbeat(gap=0.16):
    """(21/12, MINATO) lub-dub: two low thumps, the suspense under the charge."""
    a = taiko(0.35, 48) * 0.9
    b = taiko(0.3, 44) * 0.6
    out = np.zeros(int(SR * (gap + 0.35)))
    out[:len(a)] += a
    out[int(SR * gap):int(SR * gap) + len(b)] += b
    return out


def _riser(dur=2.0):
    n = int(SR * dur)
    t = np.arange(n) / SR
    f = 200 + 1600 * (t / dur) ** 2
    s = np.sin(2 * np.pi * np.cumsum(f) / SR) * 0.25 + np.random.randn(n) * 0.25 * (t / dur)
    return s * (t / dur) ** 1.5


def beat_track(total, bpm=140, start=0.0, stop=None, seed=1):
    """Simple driving taiko/hat pattern."""
    n = int(SR * total)
    out = np.zeros(n)
    stop = stop or total
    step = 60 / bpm / 2
    i = 0
    tt = start
    while tt < stop:
        pos = int(tt * SR)
        if i % 4 == 0:
            add(out, taiko(0.5, 62) * 0.9, pos)
        elif i % 4 == 2:
            add(out, taiko(0.35, 95) * 0.55, pos)
        if i % 2 == 1:
            hn = int(SR * 0.05)
            add(out, np.random.randn(hn) * env(hn, 0.001, 0.015) * 0.18, pos)
        i += 1
        tt += step
    return out


def add(buf, snd, pos):
    if pos >= len(buf):
        return
    end = min(len(buf), pos + len(snd))
    buf[pos:end] += snd[:end - pos]


def write_wav(path, buf):
    import wave
    buf = buf / max(1e-6, np.max(np.abs(buf))) * 0.89
    data = (buf * 32767).astype(np.int16)
    st = np.stack([data, data], 1)
    with wave.open(path, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(st.tobytes())
