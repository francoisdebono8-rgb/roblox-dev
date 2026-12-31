> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## SECTION MODE IN DETAIL

**The build is not a one-shot.** A 5-hour Claude Code usage limit cannot carry
the whole pipeline, so it is prompted in six sections: you approve each one, then
**clear the session** before the next. You may say "stage"; the script says
"section"; they are the same thing.

| Section | Pipeline stages | Suggested budget |
|---|---|---|
| 1 Research and design | 0 preflight, 1 research, 2 design, 2a plan, 2b asset plan | 45 min |
| 2 Code and the playable loop | 3 code, 4 map **blockout**, play the loop on placeholder art | 1.5 h |
| 3 World and visuals | 4 map (full proven layout), 5 meshes + colour + materials, 6 ui | 1 h |
| 4 Motion and sound | 7 animation, 8 vfx, 9 sfx | 1 h |
| 5 Assembly and playtest | 9b integration, 10 assembly, 10b wiring, 11 playtest + self-correction | 45 min |
| 6 Publish | 12 publish, live-server check | 15 min |

The blockout rides with code because the loop is played before art is built;
the full map rides with the other visual assets; VFX rides with motion and sound.

**Everything is in one script, so none of it depends on this paragraph being read:**

```bash
S=~/.claude/skills/create-roblox-game/scripts/section.py
python $S brief "research and plan"    # a number or the stage's words: scope, exit gate, rules
python $S resume --game "<prompt words>"   # FIRST command of every later session
python $S resume --game "<words>" --expect N   # refuses if N is not the next section
python $S handoff N --dir <game> [--ledger <run dir>]   # HANDOFF.md skeleton
python $S close N --dir <game>         # the gate. Stop only after it passes
python $S approve N --dir <game>       # you approved: safe to clear the chat
```

Every game that has had a handoff is recorded in
`.section-games.json` inside your games folder (`ROBLOX_GAMES_HOME`, default
`~/Projects/Roblox-Games`; set it in `LOCAL.md`), so `resume --game` finds it even
when the game's own folder lives elsewhere. With no matching words and more than one
unfinished game it refuses rather than guess. `close` clears any earlier approval
(a re-close after changes needs a fresh one), and a `resume` after an unapproved
close records the approval as implied by continuing.

`close` refuses while any `TODO:` survives in `HANDOFF.md`, while this section's
ledger stages are not bracketed, while the stages it owns are not `done` with
artifacts on disk, or while the section's own gate is red (validate.py for 1,
roblox-code `check.py` for 2, `--stage-gate` + `verify_wired.py` + `HANDOVER.md`
for 5, recorded publish ids for 6). Earlier handoffs are archived to
`design/handoffs/`, never overwritten, because section 5 still needs section 1's
reasons.

**What section mode changes in this skill, and what it does not:**

- **The first rule below still holds, scoped to the section.** Inside a section
  you do not stop, summarise or check in. The one new stopping point is
  `section.py close N` passing. Then you stop, and you do not start the next
  section even with budget left.
- **Stay inside Claude Code and Roblox Studio.** These are the working rules of a
  section, so the run must never need them broken: no browser-driving tools and no
  web-GUI generators (WebSearch and WebFetch are fine), never ask the user to leave
  Claude Code or Studio, and **never ask the user to enter anything in Studio by
  hand.** Screen access is for Studio only. The free asks are Play/Stop,
  Publish, approving a tool call, restarting a stuck MCP, and anything purely
  mechanical nothing of yours can reach.
- **Never offer options.** Choosing between them is an intervention under the
  project's protocol. Decide, and say why.
- **The genre is fixed when the prompt names one.** A named genre ("an
  incremental game", "a battlegrounds game") is the brief and is not an
  intervention. Research THAT genre and make every call inside it yourself:
  theme, twist, core loop, scope. Only when no genre is named do you pick one.
  One game folder and one ledger run per game.
- **Log interventions as they happen** with `run_log.py event --kind
  intervention`. Approving a section is free. Changes the user asks for that name
  WHAT is wrong count; make them, log it, update `HANDOFF.md`, close again.
- **The user's approval ("approved", "yes that's all good") is the gate.** Run
  `section.py approve N`, tell the user it is safe to clear the chat and what to
  say next, and do nothing else.
- **The ledger is initialised once, in section 1.** `run_log.py init` refuses an
  existing run, and its default `--dir` is relative to the working directory, so
  every later call passes the absolute `--dir` and `--run` from `HANDOFF.md`.
- **Screen access is asked for at the start of EVERY session**, not once per run.
  A grant does not survive a cleared session.
- **Save the place at every section close.** A crash between sessions is the
  same loss as a crash mid-run.
- **Fan-out is allowed inside sections 3 and 4**, and every worker is fanned in
  and its manifest checked before `close`. A worker still running when the
  session is cleared is a lost stage.

The same rules are printed by `brief`/`resume` and copied into every
`HANDOFF.md`, so a cold session gets them from the file.

---
