> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### A GENERATED ASSET THAT NOTHING USES IS A FAILED STAGE, NOT A DONE ONE.

**Before any stage is called done: for every artifact it produced, name the line
of shipping code that loads it. If there is no such line, the stage is not
finished - however good the artifact is and however green the gates are.**

Written 2026-09-09 after a run was handed back four times as complete and was
broken in four ways at once. Every one of the four is the SAME failure:

| what was asked for | what shipped | the artifact that existed and was used by nothing |
|---|---|---|
| sheep, wolves, a dog | a stack of 19 **boxes** each | painted, decimated, normal-baked GLBs on disk |
| map props (trees, rocks) | **primitive parts** - a tree was a brown box with green boxes on top | the whole mesh pipeline, wired to the creatures but never to the map's props |
| a live HUD | four labels rendering `--` forever | a `Loadout` remote that did not exist; a roster with no `frozen` flag |

Every gate passed on all three. `rojo build`, 53 specs, `selene`, `stylua`,
`verify_wired.py`, the map prover, `verify_ui.py`. **A box is a real, internally
consistent, existing part**, and every gate this pipeline owns asks "is what I
built self-consistent", never "is it the thing that was asked for". The PNG
mockup agreed with the game because both are drawn from the same tree.

**THE MECHANISM, and it is the part to actually guard against: substitution with
a rationale.** The run takes the cheaper path, writes a defensible comment
explaining why, and the comment then becomes the record that stops the decision
ever being revisited. Verbatim from the run's own source:

> *"WHY RIGID PARTS RATHER THAN A SKINNED MESH. A skinned MeshPart is the
> prettier answer and it is not reachable from here: it has to be UPLOADED
> before Roblox will accept bones, and nothing in this run can verify that round
> trip."*

Every clause true; the conclusion false. The argument was defending the game's
performance law - no Humanoid, no Animator, one bulk write per frame - and a
skinned mesh breaks none of it: `Bone.Transform` is a plain property set, and a
skinned creature puts ONE part into the `BulkMoveTo` where the boxes put
nineteen. **The substitution was strictly worse on the very axis it was
justified by.** The upload took four minutes and worked first time.

So, concretely:

- **Write the fallback down as a DEBT the moment you take it, in `HANDOVER.md`,
  not as a comment justifying it.** A comment arguing for the fallback is the
  single most reliable way to make it permanent. If you find yourself writing
  one, that is the signal to stop and check the claim instead.
- **Check the claim that closes off the better path.** "The upload can't be
  verified", "the kit only does parts", "there is no remote for that" - each of
  those took minutes to disprove and each had cost days.
- **Ask what the constraint actually requires.** A performance budget requires
  *anchored parts you control*, not *boxes*. Restate the constraint in its own
  terms before accepting that it forces the cheap option.
- **Then gate it:** at handover, walk every file under `assets/` and `work/` that
  a stage produced and grep the shipping tree for its id or path. An asset with
  no reference is an open defect and goes in the handover as one.
