> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### A TOOL YOU WRITE DURING A RUN BELONGS TO THE SKILL, NOT TO THE PROJECT.

**Before a stage is done: any script it needed that would help the NEXT build is
copied into the owning skill's `scripts/`, parameterised so it takes paths as
arguments. A tool left in `<project>/tools/` dies with the project.**

Written after a user asked the obvious question: why had new tools not been
baked into the skill? They were
right, and the gap was in this file: nothing said where a new tool goes,
so every one of them was written to solve today's problem in today's project and
left there. That run produced eight genuinely reusable scripts - a skinned
quadruped exporter, a map mesh bake, a Rojo-safe rbxmx bake, a
dead-label gate proven to catch its own defect - and every one of them was
sitting in an abandoned project's `tools/` directory. The next run would have
rebuilt them from scratch, badly, exactly as they were built badly the first time.

The existing rule ("the pipeline must live in files") only says *put it in a
file*, and a project file satisfies that. This is the missing half.

**Where things go:**

| Kind of tool | Home |
|---|---|
| Blender, mesh generation, rigging, export, upload | `roblox-3d-model/scripts/` |
| Map layout, provers, rbxmx baking | `roblox-map/scripts/` |
| GUI emitters and UI gates | `roblox-ui/scripts/` |
| Animation authoring and pose verification | `roblox-animation/scripts/` |
| Contract, stage gates, orchestration, recovery | `create-roblox-game/scripts/` |

**Three conditions on the promotion, or it is not worth doing:**

1. **It takes paths as ARGUMENTS.** A hardcoded `ROOT = __file__.parent.parent`
   is a project script wearing a skill script's clothes. `argparse`, with the
   project layout as defaults.
2. **Its docstring carries the DEFECT it exists for**, with the date and the
   symptom. That is what stops the next run deleting it as unexplained, and what
   makes it obvious when it applies.
3. **A gate must be proven to FAIL.** Break the thing it checks, watch it go red,
   put it back. A check that cannot fail is not a check, and one that has never
   been seen failing is not known to be a check.

**A NEW CAPABILITY is what gets stranded, not an edit.** The audit that followed
this rule swept every project on the machine and found exactly one with stranded
tooling. Previous runs had promoted their fixes correctly - because those were
EDITS to scripts that already lived in a skill, so there was nowhere else to put
them. The run that stranded fourteen scripts was the one that built two genuinely
new capabilities (a quadruped rig-and-skin chain, and a map mesh pipeline). A new
capability has no existing file to edit, so the natural home is the project, and
that is the moment the promotion has to be deliberate.

**So the trigger is: "I am creating a script that does not exist yet."** That is
when it goes in the skill.

**And prefer promoting a GATE over adding a paragraph here.** This file is past
13,000 words, and the measured failure mode of that length is being skimmed - a
complete and correct seven-rule cost section was read past and violated across an
entire session by the agent that wrote it. A twenty-line script that exits 1
does not depend on anybody reading anything.
