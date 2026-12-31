> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## How this skill is kept honest

**WHEN A HUMAN FINDS A DEFECT, WRITE A CHECK.** If someone looking at the map
finds something wrong, the fix is **not** to correct that map - it is to add the
check that would have caught it, then fix the map. P1-P9 ask "is the built
geometry what the spec declared", and every one of them can pass on a map that
is obviously wrong to a person. P10-P13 exist because a human had to point each
of them out:

| Check | The complaint it came from |
|---|---|
| **P10 Coplanar surfaces** | the central circle looked glitchy: a plaza deck and rim both topping at y=1.20 flickered |
| **P11 Empty space** | a lot of empty space, and players have short attention spans |
| **P12 Entrances** | a door should face a position that a path can reach |
| **P13 Feature dressing** | the corners of the lake were empty, where there had been rocks |

P13 is the sharpest lesson: switching a pond to Terrain water **silently removed
the rock ring around it**. Every geometry check still passed.

**Tuning a check is not the same as weakening it.** P10 was correctly noisy at
first and needed three genuine exemptions - trim thinner than 30% of the face it
sits on, a shared area under 12 studs squared (invisible in game), and walkable
route surfaces, which are *meant* to meet at one height. Each is a stated reason,
not a threshold nudged until the number went green. Where a threshold really is
wrong for the genre, say so in the spec rather than quietly editing it. Expect
the checks to pull against each other: adding props to satisfy P11 pushed P5
sightlines below its floor. That tension is the design space.

**SCOPE A NEW CHECK BEFORE TRUSTING IT.** P15's first version reported eight
failures, all deliberate architecture; P14's first version reported 216 false
positives. A check that fires on correct work will be ignored, and then it is
worse than no check. Narrow it to the defect it was written for, and say in the
docstring what it deliberately does not look at.

**VERIFIERS MUST FIND THEIR OWN TARGET.** `verify_build.lua` once had a map name
hardcoded at the top; a later map had another name, so every run returned "not
found" and was skipped - while 361 mesh parts sat in the map wearing default
grey. The check for exactly that defect was already written, inside the file
that could not run. The verifiers now locate the map themselves.

**THE PIPELINE MUST LIVE IN FILES, NOT IN THE CONVERSATION.** For most of this
skill's life the real builder was typed inline into `execute_luau` and never
written down; recovering it from a chat transcript recovered a PRE-FIX version,
which put the lake back on its side. The builder is `scripts/luau/build.lua` and
the runbook is `scripts/build_map.py`. If you find yourself pasting geometry
code into a tool call, stop and put it in the file first.

**What this skill takes from the common "building maps" convention:** a folder
hierarchy, not a flat Model (`Terrain/Structures/Landmarks/Props/Spawns` under
one root, with an `Origin` part at (0,0,0) as PrimaryPart), and verification of
the PLACE, not just the spec. Deliberately not adopted: "all structures must
connect to the ground plane" (a sky map is the counter-example, and a common
genre), and the stateful chunked build-in-Studio process (the spec file IS the
state, so Studio is written once from a description that can be re-emitted).

---
