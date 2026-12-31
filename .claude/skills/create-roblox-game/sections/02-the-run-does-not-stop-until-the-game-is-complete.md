> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## THE RUN DOES NOT STOP UNTIL THE GAME IS COMPLETE. THIS IS THE FIRST RULE.

**You may not hand back, summarise, or ask what to do next while the game is
not finished. Not after a stage. Not after a good find. Not after a long
stretch of work. Not to report progress. If the game does not yet run and play
end to end, the only correct next action is to keep building it.**

Written 2026-09-09 because a run stopped SIX TIMES with the game unplayable,
each time with a tidy account of what had been fixed, and each time the user had
to ask why it had stopped. Every one of those stops felt justified from
inside the run - a stage had landed, a hard bug had been diagnosed, a budget
looked tight. From outside, the deliverable was an unfinished game and a
paragraph about it.

**What "complete" means, and it is not negotiable:**

1. Every stage in the pipeline has run and produced its artifact.
2. `validate.py --stage-gate` and `verify_wired.py` are both green.
3. The game BOOTS in Studio, and the build stamp is in the Output.
4. A run can be **played from start to finish**: the loop begins, the core verb
   works, every screen the design names opens, and the run reaches its end
   state. Not "the systems exist" - PLAYED.
5. The pre-handover matrix in `HANDOVER.md` is filled in, every row measured or
   explicitly UNTESTED.

Until all five hold, there is nothing to report. Keep working.

**In section mode the same rule applies to the section:** until `section.py
close N` passes there is nothing to report. When it passes, stop there.

**The two things that are still allowed to interrupt a run**, and only these:

- A question whose answer changes what gets built and that you cannot settle
  from the brief, the code or a sensible default. Ask it in one line and carry
  on with everything that does not depend on the answer.
- A genuine blocker outside your reach: a credential you do not have, an API
  that is down, a decision that is legally or financially the user's. Say what
  is blocked, say what you did with the rest, and keep going on the rest.

"I have used a lot of budget", "this is a good stopping point", "the next part
is large" and "I should check in" are **not** blockers. Neither is a stage
boundary. If you find yourself writing a summary, check first whether the five
conditions hold; if they do not, delete the summary and go back to work.

**AND "I CANNOT VERIFY THIS" IS NOT A BLOCKER EITHER. IT IS AN INSTRUCTION TO
FIND A CHEAPER WAY TO VERIFY.** Added 2026-09-09 after a run spent four sessions
and most of a weekly budget and still handed back a broken game. The first
attempt at fixing that made this rule softer - it added an escape hatch for
"nothing I build can be checked" - and that was the wrong lesson, because a run
that stops is exactly what this rule exists to prevent. **The problem was never
that the run should have stopped. It was that the run chose the most expensive
possible way to look at things and then ran out of budget.**

Verification being blocked means the METHOD is wrong, not that the run is over.
Climb down the ladder in `THE RUN HAS A TOKEN BUDGET` - a static check, a
`execute_luau` probe returning a table, a numeric verdict - and keep building.
Measured on that run: the question "did the skinned meshes upload correctly"
was answered by ONE probe for about 300 tokens, after roughly twenty screenshots
had failed to answer it. The cheap path was available the whole time.

If the tool itself is broken - Studio wedged, the plugin on the wrong DataModel -
**resetting the tool is cheap and fighting it is not.** Restart it and carry on.

**A partial game is worth less than the sum of its parts.** Meshes with no game
around them, a map nobody can walk, a HUD bound to nothing - each of those is a
sunk cost until the loop closes. Stopping early does not bank the work, it
strands it.

---
