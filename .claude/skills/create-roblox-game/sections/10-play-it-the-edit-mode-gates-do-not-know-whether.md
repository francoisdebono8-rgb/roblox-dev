> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### PLAY IT. THE EDIT-MODE GATES DO NOT KNOW WHETHER THE GAME WORKS.

`validate.py`, `check.py` and `verify_wired.py` all answer "is the thing there".
None of them answers "does it work when a player presses the button". A run that
has not been played has not been tested, no matter how green it is.

**Stage 11 is not optional and not a formality. It has a method:**

1. **Open Studio's Output panel FIRST** - `Window > Output`. It is readable off
   the screen and it is the ONLY channel that reports the running game.
   `get_playtest_output` returns `[]` with `isRunning: true`, and
   `capture_screenshot` is edit-mode only. A whole afternoon went into guessing
   from screenshots while one log line - `icons applied: 4` - had the answer.
2. **Run a TWO-PLAYER test**, not a solo one: the Test tab's client count, then
   Play. Solo cannot exercise a single hit, so combat, combos, ragdoll, the
   parry and every hit-triggered effect are all untested by a solo run. A solo
   round also hides round-flow bugs - one run had `alive == 1` ending the round
   on its first tick, which rejected every ability, and it was invisible until
   two players were in.
3. **Capture FRAMES, not a screenshot.** `scripts/capture_frames.ps1` bursts the
   window to numbered PNGs; build a contact sheet and look at every frame. A
   still cannot show a swing, a trail that follows a blade, or a shockwave's
   radius - those exist for a few frames. This is the same method used to judge any
   motion, and it is the only way to judge animation and VFX in engine.
4. **Strip the tester's avatar costume** before judging weapon placement. A
   Roblox avatar with a large layered outfit hides a 7-stud sword completely,
   and you will conclude the weapon is missing when it is attached correctly.
5. **Make the capture prove it saw its subject.** A "Server & Clients" test runs
   FOUR Studio processes - editor, server, one per client - and they do not all
   have distinct titles. `Get-Process | Select -First 1` returned the EDITOR, a
   maximised window behind everything; `SetForegroundWindow` is then REFUSED by
   Windows when called from a background process and returns false silently, so
   the capture read that rectangle and photographed whatever was on top. It
   produced 45 confident PNGs of the chat window. `capture_frames.ps1` now takes
   `-TitleMatch`/`-Hwnd`, refuses to guess between matches, verifies it reached
   the foreground, aborts if it did not, and takes `-MoveTo` to get the window
   out from under an always-on-top panel.
6. **Build the trace BEFORE you need it.** You cannot ask a running game a
   question: `execute_luau` with `target: "server"` times out (the plugin lives
   only in the edit DataModel), and the Studio command bar runs outside Knit, so
   it cannot `GetService` anything. That left eight melee hits that visibly
   swung and did nothing, with no way to tell a rejected intent from a landed
   one - the client plays its swing animation on input, so the two look
   identical. Every gameplay service should carry a trace behind an attribute
   flag (`workspace:GetAttribute("<Game>CombatDebug")`), printing WHY an action
   was refused and, for a hit check, the target count with the nearest
   candidate's distance, facing dot and alive flag. Off by default, one lookup
   when off, and it turns a two-hour guess into one line of Output.
7. **Check that you are measuring the number the GAME uses.** Damage was landing
   the whole time; I was reading `Humanoid.Health`, which this game does not use
   - it keeps health in its own state service. Both players read a flat 100/100
   while their HUDs read 90/90 and dropped correctly. Prefer the end-to-end
   check: tile the two client windows side by side and read the VICTIM's own
   health bar. That measures the whole chain, and it cannot be measuring the
   wrong field.
