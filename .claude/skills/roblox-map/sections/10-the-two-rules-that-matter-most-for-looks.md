> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## THE TWO RULES THAT MATTER MOST FOR LOOKS

The prover checks whether the map WORKS; it has nothing to say about whether it
looks like a game anyone would open. Judge that from a wide screenshot before
calling a stage done.

### 1. Build from a reference image, never from imagination

Search for a reference, **download it, and actually look at it**, then build to
what it shows.

```bash
# find one, download it, then READ it - do not describe it from memory
curl -sL -o refs/cottage.jpg "<image url>"
```

Reasoning about what a cottage looks like produced a box with a lid, three times
running. One reference produced six concrete corrections in a single look: the
roof is as tall as the walls, the gable faces front, half-timbering carries the
character, windows are round and arched rather than rectangles, nothing is
plumb, and the building meets the ground on a mound. The cost is one search and
one `curl`; the alternative is several rounds of guessing. `scripts/theme.py
extract refs/*.png --name my_map` turns reference images into a palette theme.

### 2. Mesh first. Parts are the exception, not the default

**This is GATED, not advised.** `spec.py` refuses to load a spec that builds a
mesh-class kit (tree, treeline, pine, rock, boulder, scatter, cottage, house,
hut, stall, cart, mound) out of parts. Opt out per spec with
`"parts_are_deliberate": "<reason>"` - never by silence.

Why it is a gate: a shipped map had `grep -c mesh design/map.json` returning
**zero** - 75 scatter entries, 16 trees, 7 treelines and a cottage, all parts.
The prover passed all 16 checks the whole time - reachable, sealed and lit are
all things a map made entirely of boxes does perfectly. Every rule was already
written down. Being written down was not enough.

| Use a mesh for | Because |
|---|---|
| trees, bushes, rocks, boulders | organic shapes; also 1 instance instead of 5 |
| houses, stalls, carts, fences | detail that parts can only fake |
| ground mounds, lake beds | a squashed dome is not expressible as a part at all |
| anything repeated more than a few times | instance count is the performance lever |

**A worked example of why.** A wide shallow ground dome sized (60, 11, 60) was
built as a `Ball` part. A Roblox Ball takes its diameter from the **smallest** of
the three size components, so that "60-stud dome" was an 11-stud sphere. There
is no part that makes a squashed dome.

A greybox is the exception the gate allows for: boxes standing in for buildings
while the layout is proven. A placeholder must be visibly one, and it is an open
debt until a mesh replaces it.

---
