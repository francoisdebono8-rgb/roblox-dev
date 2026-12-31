> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## A PLACEHOLDER MUST BE A STRING THE LIVE CODE CAN NEVER PRODUCE

**Never use `--`, `0`, `...`, `—` or an empty string as a dynamic label's
placeholder. Use a sentinel like `<unbound>`.** And then gate on it: every label
carrying the sentinel must be named by some controller, or the build fails.

Measured in a real build. A shipped HUD had four labels - an ammo counter and three
rows of a freezing panel - that **no line of code anywhere could write**. The
ammo count lived in a server-side table that was never broadcast; the freezing
rows were fed from a roster that did not carry a frozen flag. They rendered `--`
for entire runs, in front of the user, while sheep actually froze to death.

Nothing caught it, and the reason is the interesting part:

- `verify_ui.py` passed, because it checks **layout** - nothing touching, nothing
  off-centre, no box round a button. A dead label is laid out perfectly.
- The PNG mockup agreed with the game, because **both are drawn from the same
  tree**. That agreement is this skill's core strength and it is exactly why it
  cannot see this class of bug.
- `--` **reads as a plausible empty value.** It looks like "no ammo yet", not
  like "this label is wired to nothing". A sentinel that no formatter could ever
  emit turns a silent defect into an obvious one on the first screenshot.

The gate is about twenty lines: walk the built `.model.json`, collect every named
node whose `Text` is the sentinel, and require the name to appear in the client
source. Two shapes count as a reference - the literal (`"AmmoCount"`) and an
**assembled** one (`` `BankRow{i}` .. "Name" ``), so split the name on digit runs
and require each segment; a name with no digits must appear literally. Getting
that wrong matters: a first version understood only the literal form and reported
ten *working* labels as dead. **A gate that cries wolf gets switched off, which
is worse than not having one** - so when a new check disagrees with something you
have seen working in game, the check is wrong until proven otherwise.

Then prove the gate fails. Rename one binding, watch it go red, put it back. A
check that cannot fail is not a check.
