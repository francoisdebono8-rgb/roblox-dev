> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### ASK FOR SCREEN ACCESS IN THE FIRST MINUTE. NOT WHEN YOU ARE STUCK.

**Stage 0 now includes one request, and it is the first thing the run does:**

```
request_access(apps=["Roblox Studio"],
  reason="Play the game and watch it, which is the only way several whole
          classes of defect are visible at all.")
```

Ask BEFORE research, before design, before anything. Two reasons, both measured
on 2026-09-05/06:

1. **The consent card renders on the PC, not in the conversation.** A user
driving the machine remotely could not see the card at all,
so it could not be granted when it was finally needed. Asking at the start,
while the user is still at the keyboard, is the only time the answer is reliable.
2. **Asking late means asking after the damage.** That run reached "handover"
   with the whole UI at the wrong scale, every ability rejected, weapons hanging
   through the floor and four of eleven VFX called by nothing - and every gate
   was green, because every gate ran in EDIT MODE. The first playtest found four
   defects in ten minutes.

Granted once, it lasts the session. Then the run is genuinely unattended: it can
play, look, and fix without another interruption. That is the point.

**In section mode the session is cleared after every section, so ask again at
the start of every section**, before `section.py resume`.
