> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Running it

**FAN OUT THE ASSET BLOCK. This is the default now, and it was earned.**

Stages 4-9 run as parallel `roblox-asset-*` workers. Stages 0-2b and 10-12 stay
on one thread. Wrap the run in the orchestrator's ledger either way:

```bash
python ~/.claude/skills/roblox-build-orchestrator/scripts/run_log.py init --run my-game --mode fanout
```

| Stage | Worker | Model |
|---|---|---|
| 4 map | `roblox-asset-map` | **opus** |
| 5 meshes | `roblox-asset-mesh` | **opus** |
| 6 ui | `roblox-asset-ui` | **opus** |
| 7 animation | `roblox-asset-anim` | **opus** |
| 8 vfx | `roblox-asset-vfx` | **opus** |
| 9 sfx | `roblox-asset-sfx` | haiku |

The tiering rule: **if a human will LOOK AT what the worker produces, the worker
has to be able to judge it.**

The tempting rule is "a gate can check this stage, so it can run cheap" - and it
is wrong, because gates catch CATEGORICAL failures, not quality. A gate
that refuses a map built from boxes has nothing to say about whether the props
you generated instead look good. Poor-looking trees and rocks were the
verdict that ended a map stage which passed all 16 prover checks.

And the fan-out economics point the same way. The saving comes from images
staying INSIDE the worker - contact sheets, paint sheets, UI mockups, orientation
sheets are expensive and never leave a context once read. A worker that cannot
judge its own render has to ship it to the parent to be judged, which re-imports
the exact cost the split was buying. So the model that looks at the sheet must be
the model that can judge it.

That covers map, meshes, UI, animation and VFX - everything a player sees. Sound
stays on haiku because nothing in this pipeline can hear: sfx is chosen by
listing name and measured duration, which is search-and-record work, and a human
still has to listen before launch. Market research stays cheap because it gathers
and cites, while the genre decision it feeds is never delegated at all.

Most of the saving does NOT come from tiering anyway. Context isolation is the
larger half and applies at every tier, so a nearly-all-Opus fan-out still captures
most of the win. Raise a worker rather than ship a subtly wrong asset.

**Why, measured 2026-09-02 on a solo run of the whole pipeline.** The reason is
not wall-clock - that was worth about thirteen minutes waiting on a GPU. It is
token cost, and it has two independent halves:

1. **Context.** Every tool call re-sends the whole conversation, so in one long
   window the *n*-th call carries everything before it and total cost grows
   closer to quadratic than linear. By the end of that run, one-line Studio
   probes were dragging the map prover, the UI stage and every render along with
   them. A worker's eighty interior calls cost the parent one report instead.
   Images are the sharpest case: contact sheets, paint sheets and screenshots are
   expensive, never leave a context once read, and re-send forever. In a worker
   they stay in the worker.
2. **Model tier.** The per-agent models above already existed and went entirely
   unused, because tiering only applies to work running inside a subagent. That
   run did market research and sound sourcing on Opus. Both are haiku work.

**What fan-out does NOT buy, and do not pretend otherwise.** Five of the six
defects in that run's mesh stage lived at the **seam between stages**, not inside
one: a mesh built as a blade when the concept was a whole sword, an unhidden Neon
part left inside the finished mesh, a texture that attaches to nothing, a number
passed where a Content string belongs. A worker in isolation produces four
correct meshes, returns a clean manifest, and every one of those still ships.
Fan-out finds them in parallel; it does not find them.

So two rules make the handoff safe, and neither is optional:

- **Workers hand back artifacts and measurements, not adjectives.** A manifest
  with measured numbers is a fact; "textures look right" is a claim. The cheaper
  model does the work, this thread checks the numbers - that is the whole deal.
- **Workers report the defects they hit, not just the output.** One that quietly
  fixes six things and reports "done" has destroyed what the integrator needed.

### STAGE 9b: THE INTEGRATION PASS

Fan-in is not the end of the asset block. On one thread, and never delegated,
walk **every cross-stage dependency the asset plan named** and check the pair
together:

- the weapon a rig holds, posed mid-swing - not the rig, and not the weapon
- the effect attached to the thing that moves, at the scale it ships at
- every generated id actually resolving in a live tree, not merely recorded

The asset plan is what makes this possible: it wrote the seams down before any
worker started, so this pass has a list rather than a hunch. Without a plan,
fan-out only multiplies workers who each believe they are finished.

Bracket each stage with `run_log.py start/end`, log every intervention as it
happens, and finish with `run_log.py report` and `run_log.py decide`.

The division of labour between the two skills: **this one defines the pipeline,
the orchestrator times and logs it.** Do not put stage logic in the orchestrator
or ledger logic in here.

Stage-by-stage commands, with the exact input each skill wants and the exit
criterion for each: `references/pipeline.md`.

Which MCP server to connect, what it can and cannot do during Play, and the
known failure modes with their dates and fixes: `references/mcp.md`. Read
it once before the first run - two of those failures are open bugs with no fix,
and one of them silently turns the server off after a Studio update.

**Delegating to another agent or tool does not fix a cost problem caused by
method.** Costed on one project: splitting the run across a second coding agent
would have prevented NONE of the four things that actually cost that run -
Studio screenshots, a wedged Studio, five discarded artifacts, and art built
before the loop was verified. It would only have removed cost from stages that
were already cheap, and charged a coordination tax back in review, integration
and debugging code you did not write. Fix the method first.

**Safeguards for any delegated worker, including this skill's own subagent
fan-out.** A worker that dies silently is the `skip` failure wearing a different
hat. Judge a delegated stage by a manifest that validates, never by files
appearing or by an exit code; write to temp and move atomically so a partial
artifact never passes for a finished one; time-box then take the work back; and
check the worker is ALIVE before waiting on it - a dead worker and a slow one are
indistinguishable, and the difference is a wasted timeout.

**When the infrastructure breaks mid-run, repair it rather than asking**:
`references/recovery.md` plus `scripts/recover_mcp.py`. The MCP half is proven -
a real dead connection was diagnosed, repaired and verified with no human input
on 2026-08-30. The governing rule for all screen driving is there too: never
click a coordinate from a frame you have not just re-taken, and never accept a
screenshot as proof - verify through a channel that is not the screen.

---
