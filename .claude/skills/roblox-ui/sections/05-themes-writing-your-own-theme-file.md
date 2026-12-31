> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

## Themes: writing your own theme file

A spec's `"theme"` is either an inline object or a path to a JSON file, resolved
relative to the spec. `references/theme.json` is the default and the template to
copy. Every value in it is read by the renderer and the emitter from the one
file, so changing it restyles the PNG and the `.model.json` together.

| Key | Meaning |
|---|---|
| `stroke` | Outer `UIStroke` thickness on panels and buttons (default theme: 5) |
| `textStroke` | Default text stroke (4); override per label, 0 for small dark text |
| `corner` | Corner radius as a scale (0.2) |
| `shadowOffset` | Pixels the depth-stack shadow sits below the face (7) |
| `outline` | Hex colour of every stroke |
| `backdrop` | Preview-only ground: one hex, or two hexes for a vertical gradient |
| `backdropImage` | Optional preview-only screenshot of your game world to judge the UI over; never emitted |
| `palette` | Named colours (`panel`, `gold`, `green`, `ink`, `onDark`, ...). Elements refer to them by name; never hardcode a text colour |
| `font`, `fontStyle` | `FredokaOne` (default, bundled), `BuilderSans`, `SourceSans`, `Merriweather`, `Montserrat`. Only Fredoka previews exactly; the others fall back to a system font in the PNG and Studio is truth |
| `flat` | `true` emits solid fills instead of the top-lit gradient |
| `highlight` | `true` turns the inset highlight on theme-wide |
| `motion` | Hover, press and open-style numbers, emitted as attributes and played by `references/UIController.client.lua` |

Panels take `alpha` for translucency.

**Surfaces carry a PATTERN layer, not just a gradient.** `scripts/patterns.py` draws
sheen, stripes, dots, clouds and grain; any panel/button/frame takes
`"pattern": {name, colour, opacity, tile, fade}`. Leaving it out is why a UI built
from shapes alone reads flat. Upload `pattern_*.png` with the icons. A patterned
surface moves its children into a `Content` frame so a layout never grabs the
pattern.

**Motion is data too.** A theme's `"motion"` block (hover scale/rotate/time/style,
press scale/time, page open style) is emitted as attributes and played by
`references/UIController.client.lua`. Many games open menus INSTANTLY and put the
motion on buttons and content. The PNG cannot prove motion - playtest it.
