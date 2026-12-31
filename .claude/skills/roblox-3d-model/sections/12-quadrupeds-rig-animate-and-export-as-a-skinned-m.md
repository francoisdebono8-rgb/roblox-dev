> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Quadrupeds: rig, animate, and export as a SKINNED mesh

Promoted from a real build 2026-09-09. Four-legged creatures are not covered by
the R15 rig, so this chain exists to fit one:

| Script | Does |
|---|---|
| `probe_rig.py` | Report what is actually inside a rigged blend before building on it |
| `quadruped_rig.py` | Fit a 19-bone armature by MEASURING the mesh, then skin it explicitly - Blender's `ARMATURE_AUTO` binds ZERO vertex groups on these meshes, silently, with no error |
| `quadruped_anim.py` | Gaits from footfall phases: walk LATERAL, run DIAGONAL, lunge BOUND |
| `export_skinned.py` | Export a Roblox-ready skinned GLB, and emit each bone's swing axis expressed in its OWN rest basis |

**Export as a skinned mesh, not as one rigid box per bone.** A previous build did
the latter and argued for it - a skinned MeshPart must be uploaded before Roblox
accepts bones, and the run could not verify that round trip. The upload works,
and the performance law it was really defending (no Humanoid, no Animator, one
bulk write per frame) is BETTER served by the mesh: `Bone.Transform` is a plain
property set, and a skinned creature puts ONE part into a `BulkMoveTo` where
nineteen boxes put nineteen.

`export_skinned.py` refuses to ship a mesh Roblox will render wrong: more than 4
influences on any vertex (Roblox silently drops the rest, which reads as a limb
tearing on one animation frame), or any vertex bound to no bone at all. It emits
the swing axis per bone because `Bone.Transform` is expressed in the bone's own
rest frame - a hardcoded X rotation is right for some bones and quietly wrong for
others, which reads as "the walk looks a bit odd" rather than as a bug.
