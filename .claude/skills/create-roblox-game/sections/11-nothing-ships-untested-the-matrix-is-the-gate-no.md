> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### NOTHING SHIPS UNTESTED. THE MATRIX IS THE GATE, NOT A SUGGESTION.

**A run is not finished when the gates are green. It is finished when every
element of the game has been exercised IN PLAY, with two players, and the result
written down.** "It compiles", "it synced", "the asset exists" and "the same code
path works for the other one" are not results. Neither is a screenshot of the
thing sitting still.

Measured across two handovers of the same project: the first was declared done
with all four code gates green, 78 specs passing and a wiring gate covering 51
names, and it was broken in six ways. The second was declared done after ONE
fighter had been played, and the other two were described as "proven by the same
code path" - which then hid a bug that made a surviving player unable to change
fighter at all. **The untested half is where the defects are, every time.**

**Before the word "done", fill this in and put it in `HANDOVER.md`. Every row
gets a measurement or the word UNTESTED. There is no third option, and an
UNTESTED row must appear in the handover's own "not verified" list.**

| what | what counts as tested |
|---|---|
| every **fighter** | selected through the real UI, spawned, and played - not just present in the config |
| every **weapon** | attached, and its extents MEASURED against the floor and the hand at rest, plus looked at mid-swing |
| every **move** (E, R, ultimate, dash, block, parry) | fired in game, its effect observed, its cooldown seen to run |
| every **VFX in the manifest** | seen firing, at the right place, at a size that does not blank the screen |
| every **animation** | playing on a real character holding the real weapon, and the weapon carried the way the reference says that class is carried |
| **locomotion, per playable character** | stand, walk, run, jump, land - **watching the LEGS**. An authored idle at `Idle` priority masks the default walk, and it breaks only the character it was authored for |
| every **UI page** | run through `verify_ui.py` with nothing touching, nothing off-centre, and no frame drawing a box round its child |
| every **UI screen** | open in play, every dynamic label showing a live value and not its mockup placeholder |
| every **sound role** | heard, or explicitly listed as unheard - nothing in this pipeline can hear |
| the **round loop** | at least two full rounds, including the transition and the intermission |
| **damage and elimination** | landed by one player on another and read off the VICTIM's own HUD |

**Three rules about the matrix itself:**

1. **"Same code path" is not evidence.** Two of the three fighters in one game
   shared one attach function with the third, and the shared function was
   correct - the bug was in a service that gated on the wrong thing, and it only
   appeared for a player in a state the tested fighter never reached.
2. **Test the thing a PLAYER does, through the interface a player uses.** Driving
   a remote from the command bar proves the remote works. It does not prove the
   button is wired to it, that the screen is open when it should be, or that the
   server accepts it in the state the player will be in.
3. **A row you could not test is a row you WRITE DOWN.** Scaling the verification
   down is the user's call, never the run's. Handing over a list of four honest
   UNTESTED rows is a good outcome; handing over silence is not.
