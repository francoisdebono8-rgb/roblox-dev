> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### EVERY STAGE RUNS. `skip` IS NOT AN ENDING.

**A run does not get to choose which stages it does.** Meshes, animation and VFX
are not optional polish that a working game can be declared without - they are
three of the six things the brief asks for, and a build that ships without them
has not built the game, it has built the parts of the game that were easy.

Measured 2026-09-02, and it is the reason this section exists. A run delivered a
complete, playable RPG with all four code gates green, a PASSing map prover and a
green handover gate, having marked meshes, animation and VFX `skip` and taken
their fallbacks. Every gate agreed it was finished. The user opened it, went
looking for the KeyframeSequences, and found none - because none had ever been
authored. The honest report said so; that was not the problem. The problem was
that **the pipeline had no way to disagree with the run about it**, so "I chose
not to do that stage" and "that stage is done" produced the same green.

So:

- `skip` is a status a stage may hold **during** a run, never at the end of one.
- Taking a fallback is a *checkpoint*, not a *destination*. It buys the run time
  to keep moving; it is redeemed before handover, in the same run.
- `validate.py --stage-gate` FAILS on any stage still marked `skip`. That is the
  code enforcing it, because a rule that is only written down gets forgotten and
  this one already was.
- If a stage genuinely cannot run on this machine - no GPU quota, no rig, an API
  that is down - that is an `external` debt with a named blocker, recorded with
  `roblox-build-orchestrator/scripts/run_log.py event --kind fix --level external`. "I ran out of enthusiasm" is
  not a blocker, and neither is "the game already works without it".

**And the fallback must be judged against the thing it replaces, not against
nothing.** A parts-built sword looks fine in isolation and wrong the moment it is
in a hand mid-swing. Which is the next rule.
