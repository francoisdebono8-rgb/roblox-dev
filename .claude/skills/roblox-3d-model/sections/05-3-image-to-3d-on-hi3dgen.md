> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### 3. Image to 3D on Hi3DGen

Hosted, not local: Hi3DGen needs a 16GB NVIDIA GPU, and without one (for example a card with
less VRAM, or no CUDA) local generation is impossible rather than merely slow. Kaggle is
OFF (see the notice at the top), so that leaves the Space:

**Kaggle: OFF. Do not use it.** See the notice at the top. `kaggle_run.py` now
stops with that message instead of running.

**A HuggingFace Space (one-offs only).** `python scripts/image_to_3d.py --image
work/concept.png --out work/high.glb`. Free ZeroGPU is **300 GPU-seconds per
day** against a generation of minutes, which is one or two meshes. Fine for a
single test, useless for a set of sixteen.

Expect a GLB of roughly 600k faces and tens of MB. Both paths also save the
normal-bridge image the model produced internally, which is the best diagnostic
when a mesh comes back wrong: if the bridge is wrong, the concept was the
problem and no reseed will fix it.
