> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### THE RUN HAS A TOKEN BUDGET AND IMAGES SPEND IT OVER AND OVER

**Nothing in the verification sections above becomes optional here.** A weapon
held by the blade shipped once already. What changes is the MEDIUM: the checks
run on numbers, and a picture is spent when a number says to, or once at
sign-off. A run that dies at stage 8 because it spent its budget looking at
stage 4 has verified nothing.

**The cost model, because it is not intuitive.** Input dominates, and it is not
linear: every tool call re-sends the whole conversation, so a run costs roughly
(number of calls) x (average context). Two consequences that decide how to work:

- **An image costs its tokens ONCE and then again on every later call in that
  window.** A screenshot is ~1.7k tokens; read at call 100 of 300 it costs
  1.7k x 200 = **340k**. This is the single biggest lever in the pipeline.
- **A number is free by comparison.** A verdict line is 20 tokens and it is the
  same evidence, provided the tool states the band and judges itself.

**The rules:**

1. **Every verification tool returns a VERDICT, not an artifact.** State what
   correct is as numbers, judge against them, answer `PASS` or `LOOK - <reason>`.
   `PoseStrip` does this via `Shared.Core.PoseVerdict`, and the bands are covered
   by `lune run test` so they cannot quietly drift. `verify_ui.py` already worked
   this way. **Then iterate on the text and spend the screenshot on LOOK or on
   sign-off.**
2. **State the POSE target for the clip, not just the universal checks.** A grip
   can be geometrically perfect and still be a lance - `wrist=180` and
   `pitch=+15` describe that exactly. `expect = { { "pitch", 20, 60 }, { "wrist",
   0, 160 } }` turns "does it look natural" into something that fails in text.
3. **Crop and scale before reading any capture.** A full 1928x1040 viewport is
   ~1.8k tokens; the same subject cropped to 800x400 is ~430. Four times cheaper
   on the read AND on every re-send. Never read a full-screen grab to inspect
   something hand-sized.
4. **Never `cat` a generated data file.** One dump of a keyframe builder cost
   ~20k tokens in a single call on this project and answered a question that
   `grep -c` would have answered for 50. Read a line range or grep for the shape.
5. **Batch probes into one call.** One `execute_luau` returning a table beats six
   returning one value each, and the gates run as one chained command. Sweep N
   candidates in ONE strip, not N runs - that is what the sweep modes are for.
6. **In fan-out, images must never cross back to the parent.** A worker looks at
   its own contact sheets and returns numbers plus a verdict. A worker that ships
   its render up to be judged has re-imported the exact cost the split was
   buying, which is why the workers that produce visuals run on a model that can
   judge them.
7. **The 30-minute stall rule is also a cost rule.** A dead end does not just
   waste its own calls; it sits in the context and is re-sent by every call after
   it. Take the pre-authorised fallback and move.
8. **DRIVING STUDIO'S UI BY SCREENSHOT IS THE MOST EXPENSIVE WAY TO LEARN
   ANYTHING. BUDGET IT AT FIVE CALLS.** Every click needs a screenshot to aim and
   another to confirm, and each of those is re-sent forever after. Measured
   2026-09-09: about twenty round trips went into hunting for Studio's Play
   button, Stop button and Output panel, against a Studio that was wedged and
   could not have started a playtest whatever was clicked. **If five calls have
   not achieved the UI action, stop clicking and change method** - keyboard
   (`shift+F5` stopped a playtest that clicking Stop would not), an MCP call, or
   restarting Studio. Prefer `execute_luau` returning a table over any number of
   screenshots: it is a hundred times cheaper and it cannot be a stale frame.
9. **A screenshot you cannot prove is fresh is worse than no screenshot.** It
   costs full price and yields a confident wrong answer. See the stale-frame
   rule above; put a changing witness in the frame or do not read it.

**THE CHEAP-VERIFICATION LADDER. Always start at the top, and only descend when
the rung above genuinely cannot answer the question.** The first rule of this
skill stands without exception - the run does not stop - so when a check is
blocked or expensive, the move is to climb this ladder, never to hand back.

1. **A static check on files. Effectively free, and it catches real bugs.**
   `rojo build`, `lune run test`, `selene`, a grep of the shipping tree for an
   asset id. A twenty-line Python gate found four dead HUD labels that a PNG
   mockup, a layout verifier and 53 specs had all passed. Write the gate; it is
   cheaper than the screenshot that would have found the same thing, and unlike
   the screenshot it protects every run afterwards.
2. **One `execute_luau` returning a TABLE.** ~200 tokens, one call, and it cannot
   be a stale frame. It answers: does this asset load, how many bones, what size,
   is it in the tree, how many of them are there, what is selected. **Measured:
   one probe confirmed all four skinned creatures loaded with 19 bones each and
   sizes matching Blender exactly - after ~20 screenshots had failed to answer
   it.** Batch every question into that one table.
3. **A rendered artifact judged by a script**, returning `PASS` or
   `LOOK - <reason>`. Iterate on the text.
4. **One cropped screenshot with a freshness witness in frame.** Last resort,
   spent on a `LOOK` or at sign-off. Never a full-screen grab to inspect
   something hand-sized.

**And when the TOOL is the thing that is broken, reset it rather than fight it.**
Studio wedged, the plugin bound to a stale DataModel, a playtest that will not
stop - restarting Studio costs a handful of calls. Twenty screenshot-bearing
clicks aimed at a Play button that could never have worked cost far more and
taught nothing.

**Measured on this project:** judging a weapon in a hand used to take ~35
iterations of start-playtest, burst-capture 56 frames, build and read contact
sheets - roughly 20 calls and several images each, every image re-sent for the
rest of the window. On the numbers-first loop the same work is one
`execute_luau` and one line of text per iteration, with a single screenshot at
the end. That is the difference between millions of tokens and a few hundred
thousand, for **strictly more** checking than before: grip error, through-body
count, weapon pitch, hand height and wrist angle, on every cell, every run.
