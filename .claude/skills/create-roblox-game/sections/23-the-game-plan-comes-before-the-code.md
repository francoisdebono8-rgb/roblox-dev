> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### THE GAME PLAN COMES BEFORE THE CODE

**Stage 2a.** 23 sections - overview, pitch and USP, the 0/5/30-minute concept,
player experience, audience, market, mechanics, progression, content, world,
story, UI/UX, tutorial, art direction, audio, technical architecture, data
saving, security, multiplayer, monetisation, economy, retention, social. Each is
**answered or explicitly declined with a reason**, and `validate.py` fails on any
that is missing or a stub. The full checklist is `references/game-plan.md`.

Declining is a first-class answer, and most prototypes will decline a third of
the list - the scope law here is one core loop, no shop, no datastore. What is
banned is SILENCE. A section nobody considered and a section deliberately cut
look identical from outside, and that is the same ambiguity that let three stages
ship as `skip` under a green gate.

`content`, `world`, `art_direction` and `audio` are where the asset plan below
comes from, which is why they are not prose for a document nobody reads.
