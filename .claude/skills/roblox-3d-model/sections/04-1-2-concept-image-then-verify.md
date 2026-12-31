> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### 1-2. Concept image, then verify

```bash
python scripts/concept_image.py --prompt "a weathered brass steampunk revolver" --out work/concept.png
python scripts/concept_image.py --preset creature --prompt "a Holstein dairy cow" --out cow.png
```

Default backend is **FLUX.1-schnell on the official HuggingFace Space**, which
needs no credentials and is Apache-2.0, so its output is clean for a commercial
game. Two measured things decide this stage:

- **Pollinations' anonymous tier now serves only `sana`.** `/models` returns
  exactly `["sana"]`, and asking for `flux` silently gets the small model with no
  error. That is why an early batch of sixteen came back malformed. It is the
  fallback of last resort now, not the default.
- **Anonymous FLUX is queue-limited.** First request 12s, the very next one
  refused with "No GPU was available after 60s". The backend retries with
  backoff; `HF_TOKEN` (free account) buys priority, and the old
  Kaggle image route is OFF (see the notice at the top).

The `--preset creature` framing is not cosmetic, and **a prettier picture can
make a worse mesh**. Hi3DGen reads an estimated *normal map*, not colour, so flat
vector-style art carries almost no shading to infer geometry from. The creature
preset asks for a shaded 3D toy render precisely to give the estimator gradients,
and pins the two failures that wasted a whole batch: all legs planted (the duck
and goose each generated standing on one leg) and no ground plane or scenery (the
pig generated on grass under a pink sky).

**Then read the PNG yourself and answer four questions:**

1. Is it the object that was asked for?
2. Is it **one** object, with nothing else in frame?
3. Is the **whole** object visible, uncropped?
4. Is the background plain and separable from the subject?

Any "no" means regenerate with a corrected prompt or a new seed. This costs
seconds. Do not proceed on a "close enough".
