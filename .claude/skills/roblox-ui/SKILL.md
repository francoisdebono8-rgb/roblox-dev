---
name: roblox-ui
description: "Construire un écran Roblox à partir d'un JSON : maquette PNG, fichier Rojo et Luau du même arbre. Pour un écran neuf ; ceux de Ninja Duel suivent les maquettes du DESIGN."
---

# Roblox UI, headless

> **KAGGLE IS OFF (2026-10-19). Do not use it for any stage.** Its terms only allow
> personal, non-commercial, ML/data-science use, and running these skills' GPU
> stages there got the author's account banned for "resource abuse". Never make a
> second Kaggle account either. See the notice at the top of `roblox-3d-model`
> for the routes to use instead.

> **First time on this machine?** Read `LOCAL.md` in this folder. If it does not exist, run the
> `roblox-skills-setup` skill (or copy `LOCAL.template.md` to `LOCAL.md` and fill it in).
> `LOCAL.md` holds your paths and tool locations; it is yours and is never shared.

## Quick start: your first HUD in one minute

`examples/coin_hud.json` is a complete, passing spec (a coin counter, top-left).
Copy it next to your game, change it, and build:

```bash
python scripts/ui_build.py examples/coin_hud.json --out build    # PNG + .model.json + Luau
python scripts/verify_ui.py examples/coin_hud.json               # layout, text fit, touch sizes
```

- `"theme": "default"` uses `references/theme.json`. To restyle, copy that file
  next to your spec, edit it, and set `"theme": "mytheme.json"` (see Themes below).
- A label your code fills in at runtime ships as `"<unbound>"` and lists its
  longest real values in `"samples"`, which is what the text-fit check measures.
- Icons need an icons folder passed with `--icons`; leave them out until you have one.

Two halves that meet in the middle: **procedural structure** (about 80% of what
reads as modern Roblox UI needs no image at all) and a **generated icon set** for
the part that does.

Design numbers live in `references/ui-recipes.md`, measured from Roblox staff
posts and four community guides. Read it before inventing a value.

---

## The one idea this skill is built on

**A mockup drawn in a design tool is a picture of a UI, and it drifts.** So there
is no design tool here. One JSON spec resolves to one tree, and that tree emits:

| Output | What it is for |
|---|---|
| `Page.png` | The fast local probe. Sub-second, no Studio, no plugin. |
| `Page.model.json` | The deliverable. Drops into a Rojo project. |
| `Page.lua` | The transport. Paste into `execute_luau`, no Rojo session needed. |

The PNG cannot disagree with the `.model.json` about a size, a colour or a
layout, because neither is authored: both are rendered from the same resolved
tree. The Studio screenshot stays ground truth for what the renderer
approximates (font metrics, gradient banding).

This is the UI stage's version of the 2D concept gate in `roblox-3d-model`: put
the checkpoint where judging is cheap and reliable. UI is the only stage that is
natively 2D, so what you screenshot is what ships.

---

## A PLACEHOLDER MUST BE A STRING THE LIVE CODE CAN NEVER PRODUCE

Read [sections/01-a-placeholder-must-be-a-string-the-live-code-can.md](sections/01-a-placeholder-must-be-a-string-the-live-code-can.md) when you get there (2170 characters).

## Read this first: seven things that will bite

Read [sections/02-read-this-first-seven-things-that-will-bite.md](sections/02-read-this-first-seven-things-that-will-bite.md) when you get there (3631 characters).

## Workflow

Read [sections/03-workflow.md](sections/03-workflow.md) when you get there (5929 characters).

## Layout hygiene: the three things a human notices in one second

Read [sections/04-layout-hygiene-the-three-things-a-human-notices.md](sections/04-layout-hygiene-the-three-things-a-human-notices.md) when you get there (2284 characters).

## Iterate on `verify_ui.py`, not on the mockup

The mockup PNG is for a human and for sign-off. It is not the iteration loop:
an image is re-sent on every later tool call in the same context, so re-opening
it after each tweak is the most expensive way to ask a question the checker
already answers in text. `verify_ui.py` names the element, the number and the
rule it broke. **Fix against the text, then look at the PNG once, when the page
is done.**

This is not a licence to skip the look. The checker cannot see taste, colour
weight, or whether a screen reads at a glance - and it is drawn from the same
resolved tree as the layout, so it agrees with the layout by construction. One
honest look at the end, at the reference resolution.

## Non-negotiables

- **Scale, not Offset**, for size and position. The exception is
  `UIStroke.Thickness`, which genuinely has no scale.
- **Touch targets 44pt minimum.** Action buttons 70x70 on small screens.
- **Keep the thumbstick zone (bottom left), the jump zone (bottom right) and the
  36px top bar clear.** Put a hotbar bottom-CENTRE for exactly
  this reason.
- **One frame per page**, transparent, so a scripter toggles one `.Visible`.
- **`UIAspectRatioConstraint` inside grid cells**, or tiles distort.
- **Stroke thickness identical across the screen.** Mixed weights is the single
  clearest tell of beginner or generated UI.
- **Text must fit its box at a legible size**, checked by `text_fit`. Do not
  "solve" a long string by shrinking the label; widen the box or shorten the text.
- **Never hardcode a text colour.** Use `ink`, `inkSoft`, `onDark` from the theme.
  A test on a dark theme produced perfect layout with invisible item
  names because one component had a light-panel brown baked in.
- **Green price buttons, with the currency icon on them.** A convention, not a
  preference.
- **Nothing touches, everything that says it is centred is centred, and no frame
  draws a box round its child.** See "Layout hygiene" above - three checks, all
  enforced.

---

## Themes: writing your own theme file

Read [sections/05-themes-writing-your-own-theme-file.md](sections/05-themes-writing-your-own-theme-file.md) when you get there (2283 characters).

## References

- `references/ui-recipes.md` - the measured numbers, the depth stack, page
  composition, and the sources
- `references/icons.example.json` - an example icon manifest showing the prompt
  budget and the shared style anchor
- `references/theme.json` - the default theme, the template for your own
- `references/fonts/` - Fredoka and Fredoka One, used by the renderer. These font
  files are licensed under the SIL Open Font License (OFL) and may be redistributed.

## `verify_labels.py` - the dead-label gate

```bash
python verify_labels.py --ui src/ui --client src/client
```

Every label carrying the placeholder sentinel must be named by some controller,
or the build fails. This is the gate for the placeholder rule at the top of this
file, and it is proven to fail: rename one binding and it goes red.

It understands two shapes of reference - the literal (`"AmmoCount"`) and one
ASSEMBLED from a row index (`` `BankRow{i}` .. "Name" ``), because a first
version understood only the literal and reported ten WORKING labels as dead.
`--sentinel` overrides the default `<unbound>`; whatever you choose, it must be a
string the live code can never produce.
