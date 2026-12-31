> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### JUDGE AN ASSET IN THE CONTEXT IT SHIPS IN

An animation is not a rig moving. It is a rig moving **holding the weapon the
game will actually put in its hand**, and the two are not separable: a grip
offset that reads fine in a static pose can put the blade through the forearm at
the top of a swing arc.

`anim_render.py` renders the bare rig, so every animation this toolchain has ever
produced was judged without the prop. That is how a hand-typed `Tool.Grip`
survived: nothing in the pipeline ever drew the sword and the arm in the same
frame.

Two consequences, both required:

1. **Build the weapon into the animation scene**, positioned exactly as the game
   will position it, and render every frame with it attached. A contact sheet of
   a swing without the sword is a contact sheet of the wrong thing.
2. **Derive the in-game grip from that scene, never type it.** The offset you
   verified in Blender is the offset that ships, exported as data. A typed
   `Tool.Grip` is the same class of mistake as a typed mesh bound, which drifted
   47% on this project.

**A playtest screenshot is one frame.** It cannot show you a swing. The contact
sheet and the GIF are the artifacts that can, which is why they exist and why
somebody has to actually look at them.

**The write boundary.** Workers write files. One thread does every
`execute_luau`, `insert_asset`, assembly and publish. Enforced by the worker tool
allowlists, not by asking politely.

**A stage is done when the GAME USES ITS OUTPUT**, never when it produced
files, and never when a preview looked right.

That is stricter than it sounds and it is the rule this pipeline broke first. A
build once shipped with three empty ImageLabels in its HUD while every gate was
green: the icons were generated, cut out, visible in the mockup PNG,
`validate.py --stage-gate` passed because the files were on disk, and the
contract's label names were confirmed present in the emitted tree. Nobody had
uploaded them, so the shipped `.model.json` carried `Image=""`. In the same
build `CoinService` cloned a Cylinder while a finished, uploaded coin mesh sat
unused, because nothing had created the template it looked for.

`scripts/verify_wired.py` is the gate for exactly this, and it is **stage 10b,
before handover**. Run it in both passes - the static one reads the emitted
instance files, the live one probes the assembled tree through `execute_luau`
and catches what files cannot show: script-built instances, place-side installs,
and anything Rojo silently failed to apply. The counts are part of the check, so
a probe that finds none of an expected class fails rather than passing quietly.

**A stage is also done when its own exit criterion passes**, which is the
narrower test. `BUILD.md` in every new game carries the criterion for each stage. The
ones that matter: the map prover returns PASS and not UNVERIFIABLE; the mesh
manifest lists *measured* bounds; sfx roles filled equals roles requested;
`check.py` green on all four gates.

---
