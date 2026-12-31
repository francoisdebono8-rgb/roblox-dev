> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Read this first: seven things that will bite

**1. CLIP takes 77 tokens and truncates the rest SILENTLY.** The first icon batch
sent 161. Every isolation clause - "single object", "plain grey background", "no
text" - was cut before the model saw it, and four prompts came back as scenes and
pattern wallpaper. One warning line in a log was the only sign. `kaggle_run.py` (in `roblox-3d-model`)
now refuses to push an over-budget prompt, and the framing that decides usability
goes in the prompt HEAD, ahead of the subject.

**2. The Kaggle client RETURNS errors, it does not raise them.**
`dataset_create_new` on an existing dataset returns `status="error"` and the old
code caught only exceptions, so the fallback to `dataset_create_version` never
ran and the dataset sat on version 1 forever. Every reroll silently regenerated
the FIRST batch's prompts, on time, looking plausible. Prompts now carry a
`batch_id`, the kernel echoes it, and `fetch` refuses a mismatch.

**3. `ClipsDescendants` does not clip ROTATED descendants.** The angled chevron
header in every second Roblox UI reference is this trap. It lints clean, exits 0,
and throws diagonal bands across the viewport. Use a `UIGradient` hard
transparency step instead. Construction: draw the
angle as a gradient on the unrotated element, never as a rotated child inside a
clipping parent.

**4. Do not chroma key a generated icon.** Keyers compare Cb/Cr and magenta
shares the Cr axis with red, so a magenta key eats the reds and pinks that fill
an icon set. Generate on flat grey and flood fill from the border instead: this
style has a thick opaque outline, so the fill stops dead at the artwork.
`icon_cutout.py` does it.

**5. A dark stroke of 4 is a HEADING value.** Applied to 24px brown body text on
a cream panel it reads as mud. `textStroke` is explicit per label, and 0 is the
right answer for small dark text.

**6. THE PNG AND THE .model.json CAN AGREE ON EVERY VALUE AND STILL DISAGREE ON
ARRANGEMENT.** This is the one real limit of the "same tree" guarantee, and every
instance of it was found by a Studio render, never by the preview:

- Shadow and Face as SIBLINGS meant a `UIListLayout` gave each shadow its own
  cell - four tabs rendered as eight. Each element is now wrapped so the wrapper
  is the single layout item.
- The decorative `Highlight` frame inside a laid-out face claimed a slot and
  shoved price text out of its button. `UICorner`/`UIGradient`/`UIStroke` are not
  `GuiObject`s so layouts ignore them; only a Frame is caught.
- No `LayoutOrder` meant a grid came back in arbitrary order.
- `TextScaled` fills the whole label box while the renderer uses
  `height * textScale`, so Studio text ran large until a `UITextSizeConstraint`
  capped it.

- `TextScaled` **does not overflow, it SHRINKS** - without limit. So the symptom
  of text that does not fit is never text outside a frame, it is text that has
  quietly become unreadable. The renderer now shrinks to fit exactly as Roblox
  does, and `verify_ui`'s `text_fit` check measures how far each label had to
  shrink and fails below 55% of its designed size or 11pt on the worst device.
  It caught three on the first run, all descriptive text sized for a monitor.

**Render one page in Studio before trusting a set of them.**

**7. Never replace a directory inside a cloud-synced folder.**
`mv` plus `cp -r` made the sync client write conflict copies named
`<file>-<machine name>.png` holding the NEW images while the OLD files kept the
canonical names. 37 icons updated, 4
silently did not, and it surfaced only as two stale icons in a screenshot. Copy
file by file.

---
