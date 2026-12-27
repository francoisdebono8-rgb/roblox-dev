# Voix gratuites : Kokoro (OUTILLEUR, 27/12/2026)

François (27/12, 3 h 09) : plus de crédits vidIQ pour les voix, « on peut essayer l'autre ». Il avait déjà accepté le 26/12 des voix générées dans la série, à condition qu'elles soient gratuites et que le clip y gagne. Les bulles restent.

- **Le modèle** : Kokoro-82M. Il est libre (code MIT, modèle Apache 2.0) et sans crédits. Il ne demande pas de carte graphique : 33 s de voix sont faites en 32 s sur 2 cœurs.
- **Les voix** : 28 voix anglaises, américaines (`am_`, `af_`) et britanniques (`bm_`, `bf_`).
- **Sa limite** : il joue moins les émotions qu'ElevenLabs. Il est bon pour la narration et les répliques posées, moins pour un cri ou des pleurs. Les crédits vidIQ reviennent le 25/01 : les garder pour les répliques fortes.

## Installer

Les fichiers du modèle (354 Mo) ne sont pas dans le repo :

```
pip install kokoro-onnx soundfile
mkdir -p ~/kokoro && cd ~/kokoro
curl -LO https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/kokoro-v1.0.onnx
curl -LO https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/voices-v1.0.bin
```

## Fabriquer les répliques

```
python3 kokoro_voix.py ~/kokoro repliques.json voix_ep/
```

Le format de `repliques.json` est décrit en tête de `kokoro_voix.py`.

## Distribution proposée, en attente du choix de François

L'essai envoyé le 27/12 propose 3 voix par rôle :

| Rôle | A | B | C | Vitesse |
|---|---|---|---|---|
| Le petit frère, 15 ans, et la narration | am_liam | am_puck | am_echo | 1,0 |
| Le petit frère, 5 ans | af_jessica | af_sky | af_nicole | 1,05 |
| Le grand frère | am_michael | am_fenrir | bm_george | 0,92 |
| Le capitaine | am_onyx | bm_lewis | bm_daniel | 0,95 |

Le son de l'essai a été mesuré, pas écouté : c'est à François de choisir à l'oreille.
