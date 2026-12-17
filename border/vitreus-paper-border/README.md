# Vitreus Paper Border

A worn cream sheet with a torn deckled fringe, rubbed brown edges, stains and washi tape around the focused window.

![Synthetic preview of Vitreus Paper Border](preview.png)

Preview rendered from this shader over a synthetic desktop sample; it is not a screenshot of a running session. Paired inner overlays are not shown in this preview.

## Use

Download [effect.toml](effect.toml) and [shader.glsl](shader.glsl) using GitHub's **Download raw file** button and save them together in `~/.config/umbriel/shaders/community/border/vitreus-paper-border/`. Keep the license notice linked below with your files. See [installation](../../README.md#install) for details.

Also download the companion [effect.toml](../../window/vitreus-paper-overlay/effect.toml) and [shader.glsl](../../window/vitreus-paper-overlay/shader.glsl) into `~/.config/umbriel/shaders/community/window/vitreus-paper-overlay/`. This preset includes those files automatically.

Then merge this into `~/.config/umbriel/config.toml`:

```toml
[include]
files = ["shaders/community/border/vitreus-paper-border/effect.toml"]

[effects]
border = "vitreus-paper-border"
```

Append the include path to your existing `files` array and merge selectors into existing tables. Including `effect.toml` defines the preset; the selector enables it. [`config.toml`](config.toml) contains the same copyable example.

The [vitreus-paper-overlay](../../window/vitreus-paper-overlay/) companion follows the focused border; it is not applied to every window.

The Paper theme's worn sheet around the window, following the Paper shell and drawer: a torn, deckled fringe outside the sheet (each side with its own temper, calm stretches and chewed runs), a pale broken line of fibres along the tear, the edge rubbed brown to a wandering depth, soft mottling, fibres and stains, a soft brown shadow underneath, and the two washi tape strips of the settings drawer holding the top corners. The wear and grain continue inside the window edge in the companion overlay so border and window read as one sheet.

Borders apply to the focused, decorated window. Fullscreen and urgent windows do not display the border effect. The preset's `padding` reserves outward drawing space; the shader measures its geometry in logical pixels from the client hole.

## Theme palette

This preset enables `palette = true` in `effect.toml`. Artwork colours follow
Umbriel's `[colors]` accents, warning, and error colours, while retaining shading
and highlights. Set `palette = false` in that preset to restore the original
colours shown in the preview. For a border with a companion overlay, change
both presets together. Shader colour constants are the fallback colours.

## Configuration options

Edit the existing `[effects.preset."vitreus-paper-border"]` table in [effect.toml](effect.toml).
The [complete configuration reference](../../README.md#configuration-reference) explains
selection, overrides, and accepted ranges. The values below are this preset's shipped
settings, including defaults for omitted keys.

| TOML setting | Shipped value | What changing it does |
| --- | --- | --- |
| `kind` | `"border"` | Keep this kind: the source implements its `border` entry point. |
| `shader` | `"shader.glsl"` | Loads the source beside this preset; change the path only when using another compatible source. |
| `palette` | `true` | Use theme colours for artwork. Set false to restore the original shader colours. |
| `padding` | `28` | Logical pixels of extra outward drawing space. Reducing it can clip artwork; it is not a painted-width control. |
| `overlay` | `"vitreus-paper-overlay"` | Names the companion window preset. Remove this key or use an empty string for the outer decoration only. |
| `animated` | `false` | Freezes this border and its attached overlay at time zero; the shader is static. |


### Keep only the outer border

To remove the artwork over window content, remove `overlay = "vitreus-paper-overlay"`
from this preset (or set `overlay = ""`). Remove the companion path from
`[include].files` too if nothing else needs it; delete the empty include table
if appropriate. Keep the shader and its padding unchanged. Do not break an
include path or invent an overlay name to disable it. A separately selected
window effect remains independent.

### Shader controls

Edit these values in [shader.glsl](shader.glsl), not in TOML. `#define` is
active GLSL code; comments use `//` or `/* ... */`. Start with small changes
and keep paired shaders in sync.

| GLSL control | Shipped value | Visual effect |
| --- | --- | --- |
| `B` | `2.0` | Clean margin outside the hole enclosing its corners. |
| `SR` | `6.0` | Corner rounding (Paper corner_rounding 6). |
| `ROT_L` | `-0.13963` | Left tape rotation (-8 degrees, settings drawer). |
| `ROT_R` | `-0.03491` | Right tape rotation (-2 degrees). |

Save and reload; see [reloading edits](../../README.md#reloading-edits).

## Compatibility and cost

Requires Umbriel with the preset effects API introduced in [`512e2fb3`](https://github.com/noctalia-dev/umbriel/commit/512e2fb3). No previous-frame feedback buffers are used; it samples the native ring behind the border (`umbriel_sample`) and the palette. This preset is static: its shader does not read `umbriel_time` and redraws only when damaged. Per-pixel cost is bounded and small; no performance benchmark is claimed.

The supplied preview does not verify HDR, rotated outputs or fractional scaling.

## Attribution

Author/contributor: XimoCP. License: [MIT](../../LICENSES/XimoCP-MIT.txt).

Contributed by XimoCP on 2026-12-17.
