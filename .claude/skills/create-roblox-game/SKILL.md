---
name: create-roblox-game
description: "Créer un NOUVEAU jeu Roblox de zéro, une section par session (recherche, code, images, essai, publication). Pas pour Ninja Duel, qui existe."
disable-model-invocation: true
---

# Make a Roblox game, end to end

> **KAGGLE IS OFF (2026-10-19). Do not use it for any stage.** Its terms only allow
> personal, non-commercial, ML/data-science use, and running these skills' GPU
> stages there got the author's account banned for "resource abuse". Never make a
> second Kaggle account either. See the notice at the top of `roblox-3d-model`
> for the routes to use instead.

> **First time on this machine?** Read `LOCAL.md` in this folder. If it does not exist, run the
> `roblox-skills-setup` skill (or copy `LOCAL.template.md` to `LOCAL.md` and fill it in).
> `LOCAL.md` holds your paths and tool locations; it is yours and is never shared.

## START HERE. EVERY RUN IS ONE SECTION PER SESSION. THIS IS THE DEFAULT.

A game is built in six sections. You approve each one, then **clear the chat**
before the next. So the first thing the agent does, before reading further, is
map the prompt to a command and run it:

| You say | The agent runs first |
|---|---|
| "complete the research and plan stage" (optionally naming a genre) | `section.py brief "research and plan"` - a NEW game, section 1 |
| "complete the <art / code / sound / ...> stage" | `section.py resume --game "<words from the prompt>" --expect <that section>` |
| "continue with the development of the incremental game" | `section.py resume --game "continue with the development of the incremental game"` |
| "approved" / "looks good" (after a section closed) | `section.py approve N --dir <game>`, then say it is safe to clear the chat |

`S=~/.claude/skills/create-roblox-game/scripts/section.py`. `resume` finds the
game from the words alone (genre, title, folder name), reads out `HANDOFF.md`,
and prints the next section's scope, exit gate and rules. **Read `HANDOFF.md` in
full before any work.** Do one section, pass `section.py close N`, stop, and ask
for approval. Never start the next section in the same session.

**The only way to get a one-shot, whole-game run is the user asking for one
explicitly** ("build the whole game in one go"). Anything else is section mode.

---

One prompt in, a built and assembled game out. This skill owns the three stages
nothing else does - **research, design and assembly** - and delegates every
asset stage to the skill that already proves it.

```
prompt
 0 preflight    what is actually available today, checked live
 1 research     research the named genre (or pick one), argue, cite what was read
 2 design       -> design/game.json      THE CONTRACT
 2a game plan   -> game.json plan         23 sections, answered OR declined
 2b asset plan  -> game.json asset_plan   WHAT THE GAME NEEDS, per entity
 3 code         roblox-code              scaffold + four gates
 4 map          roblox-map               proven greybox/terrain layout (spec, plan, prover)
 5 meshes       roblox-3d-model          + roblox-texture-gen for colour
 6 ui           roblox-ui
 7 animation    roblox-animation
 8 vfx          roblox-vfx
 9 sfx          roblox-sfx
 9b integrate   ONE thread - every seam the asset plan named
 10 assembly    ONE thread, Studio, rojo serve
 11 playtest    a human
 12 publish     Open Cloud
```

**What the map and VFX stages are in this pack.** The map stage produces a
proven greybox/terrain layout: a spec, a plan image, the reachability prover
and the emitted build. It does not dress the map. Props (trees, rocks,
furniture, scenery) come from your own models or from the `roblox-3d-model`
skill, and "every prop is a real mesh, not a stack of primitive parts" is a
check you make at stage 9b. The VFX stage is harvest-only: effects come from a
library you build yourself by harvesting free Creator Store VFX packs you took
into your own account with `roblox-vfx`. No effects ship with the pack, so
if your library is empty the first step of the VFX stage is to harvest a pack
(see the `roblox-vfx` skill), not to hand-write emitters.

Stages 4 to 9 are the asset block: mutually independent, all downstream of the
contract. They are the only part that may be parallelised, and as of 2026-09-02
they ARE, by default - one `roblox-asset-*` worker each. See "Fan out the asset
block" under Running it for the measurement that changed this.

Everything else is single-threaded. Stages 10 to 12 by law, because the DataModel
is single shared mutable state and this project has already lost a day to that
twice. Stages 0 to 2b because they are the design judgment the whole run depends on. And stage 9b because a defect at the seam between two stages is
invisible to both of the workers that produced them.

---

## SECTION MODE IN DETAIL

Read [sections/01-section-mode-in-detail.md](sections/01-section-mode-in-detail.md) when you get there (5224 characters).

## THE RUN DOES NOT STOP UNTIL THE GAME IS COMPLETE. THIS IS THE FIRST RULE.

Read [sections/02-the-run-does-not-stop-until-the-game-is-complete.md](sections/02-the-run-does-not-stop-until-the-game-is-complete.md) when you get there (3867 characters).

## Read this before promising anything

Read [sections/03-read-this-before-promising-anything.md](sections/03-read-this-before-promising-anything.md) when you get there (2898 characters).

## The contract is the whole design

```bash
python ~/.claude/skills/create-roblox-game/scripts/new_game.py "My Game" --dir <your games folder>/MyGame
```

That lays down the `roblox-code` scaffold (by calling that skill's own
scaffolder, so there is one definition of a project and never two) plus
`design/game.json` and one stub spec per stage.

**Every stage reads a slice of one document.** The map skill reads
`design/map.json`, the sfx skill reads `design/sfx.json`, the code stage reads
`systems` and `config`. That is the same architecture `roblox-ui` and
`roblox-map` already use internally - one resolved tree, so the preview cannot
disagree with what ships - lifted up to the whole build.

`game.json` ships full of `TODO` markers on purpose:

```bash
python ~/.claude/skills/create-roblox-game/scripts/validate.py
```

fails while any survive. Every asset skill in this toolchain does something
*plausible* when handed a vague spec, and plausible is the expensive failure: it
produces files, the stage looks finished, and the defect surfaces at assembly or
in a playtest hours later. So the contract is checked before anything is called.

`validate.py --stage-gate` additionally refuses a stage marked `done` whose
artifact is not on disk. Tested: it catches the lie.

---

## The rules that make a run finish

**One core loop.** No progression, no shop, no datastore. `out_of_scope` is a
required field precisely so someone has to write down what they are not
building. Scope creep is the named risk on this project.

**Tier 2 first, and the fallback is pre-authorised.** Attempt the ambitious path,
let it fail, drop to the fallback without asking. An agent stopping to ask
permission to fall back is an intervention caused by an incomplete brief.
On sound this is now settled the other way round: the Creator Store **is** the
correct answer, not a fallback, and `roblox-sfx` explains why.

**30-minute stall rule.** One problem eats 30 minutes, take the pre-authorised
fallback so the run keeps moving, and log it.

**That protects the RUN, not the FIX.** The fallback is not permission to ship
the defect. Every stalled problem is healed before the run is called done -
always, with no exception. Measured 2026-08-31: the mesh stage stalled, fell
back, and the build shipped with Cylinder coins. The cause was a missing
`import os` in a vendored repo; one hour once, and every run afterwards has real
meshes. `run_log.py debts` gates on this and a run is not finished until it is
clean. **It lives in `roblox-build-orchestrator/scripts/`, not here** - a bare
`run_log.py` was looked for in this skill's own scripts, not found, and briefly
written off as a gate that did not exist.

Read the one you need, when you need it:

- [THE LOOP IS PLAYED BEFORE THE ART IS BUILT. THIS IS AN ORDERING RULE, NOT A SCOPE ONE.](sections/04-the-loop-is-played-before-the-art-is-built-this.md) (1479 characters)
- [A TOOL YOU WRITE DURING A RUN BELONGS TO THE SKILL, NOT TO THE PROJECT.](sections/05-a-tool-you-write-during-a-run-belongs-to-the-ski.md) (3262 characters)
- [A GENERATED ASSET THAT NOTHING USES IS A FAILED STAGE, NOT A DONE ONE.](sections/06-a-generated-asset-that-nothing-uses-is-a-failed.md) (3314 characters)
- [EVERY STAGE RUNS. `skip` IS NOT AN ENDING.](sections/07-every-stage-runs-skip-is-not-an-ending.md) (1961 characters)
- [ASK FOR SCREEN ACCESS IN THE FIRST MINUTE. NOT WHEN YOU ARE STUCK.](sections/08-ask-for-screen-access-in-the-first-minute-not-wh.md) (1349 characters)
- [A SCREENSHOT CAN BE A STALE FRAME. PROVE IT IS FRESH BEFORE BELIEVING IT.](sections/09-a-screenshot-can-be-a-stale-frame-prove-it-is-fr.md) (1770 characters)
- [PLAY IT. THE EDIT-MODE GATES DO NOT KNOW WHETHER THE GAME WORKS.](sections/10-play-it-the-edit-mode-gates-do-not-know-whether.md) (3871 characters)
- [NOTHING SHIPS UNTESTED. THE MATRIX IS THE GATE, NOT A SUGGESTION.](sections/11-nothing-ships-untested-the-matrix-is-the-gate-no.md) (3392 characters)
- [VERIFY AGAINST THE CONSTRAINT, NOT A PROXY YOU CAN MEASURE EASILY](sections/12-verify-against-the-constraint-not-a-proxy-you-ca.md) (1770 characters)
- [ATTACHING ANYTHING TO A BODY PART: HELD vs WORN, AND CHECK THE RIGHT ONE](sections/13-attaching-anything-to-a-body-part-held-vs-worn-a.md) (6956 characters)
- [VALIDATING A WEAPON IN A HAND: BUILD THE POSE STRIP FIRST](sections/14-validating-a-weapon-in-a-hand-build-the-pose-str.md) (6263 characters)
- [DIRECTION FROM THE ANIMATOR. POSITION FROM THE MESH. NEVER A REST ANGLE IN CODE.](sections/15-direction-from-the-animator-position-from-the-me.md) (2255 characters)
- [LOOK UP HOW THE WEAPON IS REALLY HELD. BEFORE, NOT AFTER.](sections/16-look-up-how-the-weapon-is-really-held-before-not.md) (2265 characters)
- [THE REST POSE IS AN IDLE CLIP. AUTHOR IT WITH THE FIRST WEAPON, NOT LAST.](sections/17-the-rest-pose-is-an-idle-clip-author-it-with-the.md) (2092 characters)
- [THE REFERENCE CHECK BELONGS AT THE BLENDER STAGE, NOT AFTER IT](sections/18-the-reference-check-belongs-at-the-blender-stage.md) (1695 characters)
- [AN AUTHORED CLIP BREAKS THE CLIPS YOU DID NOT AUTHOR](sections/19-an-authored-clip-breaks-the-clips-you-did-not-au.md) (891 characters)
- [UI: NOTHING TOUCHES, CENTRED MEANS MEASURED, NO BOX ROUND A BUTTON](sections/20-ui-nothing-touches-centred-means-measured-no-box.md) (1091 characters)
- [THE RUN HAS A TOKEN BUDGET AND IMAGES SPEND IT OVER AND OVER](sections/21-the-run-has-a-token-budget-and-images-spend-it-o.md) (6501 characters)
- [VERIFY EVERY GENERATED ASSET IN THE ENGINE, NOT ONLY IN ITS OWN TOOL](sections/22-verify-every-generated-asset-in-the-engine-not-o.md) (1473 characters)
- [THE GAME PLAN COMES BEFORE THE CODE](sections/23-the-game-plan-comes-before-the-code.md) (1019 characters)
- [PLAN THE ASSETS BEFORE BUILDING ANY OF THEM](sections/24-plan-the-assets-before-building-any-of-them.md) (2029 characters)
- [JUDGE AN ASSET IN THE CONTEXT IT SHIPS IN](sections/25-judge-an-asset-in-the-context-it-ships-in.md) (3008 characters)

## Running it

Read [sections/27-running-it.md](sections/27-running-it.md) when you get there (7145 characters).

## What this skill never delegates

The design decisions. Every one of them, including which genre, what the core
loop is, and what is out of scope - not because a subagent could not draft them,
but because those calls are the judgment the whole run depends on, and a worker
that makes them returns a decision with no reasoning the integrating thread can
check.

Also never delegated: verification of any worker's report against the artifact
it points at. A worker saying a mesh is under budget is a claim. The manifest
with a measured number is a fact. When two reports disagree, open the artifact
rather than averaging them.
