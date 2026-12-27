"""Voix gratuites avec Kokoro (OUTILLEUR, 27/12/2026).

Kokoro-82M : modèle libre (Apache 2.0), sans crédits, tourne sans carte graphique
(environ le temps réel sur 2 cœurs). Usage :

    python3 kokoro_voix.py MODELES repliques.json SORTIE_DOSSIER

`repliques.json` : liste de {"nom": "e9_grand_01", "voix": "am_michael", "texte": "Not yet.", "vitesse": 0.92}.
Chaque réplique sort en WAV 24 kHz, normalisée à -1 dB de crête, nommée d'après "nom".
"""
import json, sys, pathlib
import numpy as np, soundfile as sf
from kokoro_onnx import Kokoro

def main(modeles, repliques, sortie):
    k = Kokoro(f"{modeles}/kokoro-v1.0.onnx", f"{modeles}/voices-v1.0.bin")
    out = pathlib.Path(sortie); out.mkdir(parents=True, exist_ok=True)
    for r in json.loads(pathlib.Path(repliques).read_text(encoding="utf-8")):
        v = r["voix"]
        a, sr = k.create(r["texte"], voice=v, speed=float(r.get("vitesse", 1.0)),
                         lang="en-gb" if v.startswith("b") else "en-us")
        a = a.astype(np.float32); a *= 0.89 / max(1e-6, float(np.abs(a).max()))
        sf.write(out / f"{r['nom']}.wav", a, sr)
        print(f"{r['nom']}.wav  {len(a) / sr:.2f} s  {v}")

if __name__ == "__main__":
    main(*sys.argv[1:4])
