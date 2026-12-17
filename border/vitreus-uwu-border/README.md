# Vitreus UwU Border

Cat ears, a grape ring, twinkling stars, whiskers and a pink offset shadow around the focused window.

![Synthetic preview of Vitreus UwU Border](preview.png)

Preview rendered from this shader over a synthetic desktop sample; it is not a screenshot of a running session. Paired inner overlays are not shown in this preview.

## Use

Download [effect.toml](effect.toml) and [shader.glsl](shader.glsl) using GitHub's **Download raw file** button and save them together in `~/.config/umbriel/shaders/community/border/vitreus-uwu-border/`. Keep the license notice linked below with your files. See [installation](../../README.md#install) for details.

Also download the companion [effect.toml](../../window/vitreus-uwu-overlay/effect.toml) and [shader.glsl](../../window/vitreus-uwu-overlay/shader.glsl) into `~/.config/umbriel/shaders/community/window/vitreus-uwu-overlay/`. This preset includes those files automatically.

Then merge this into `~/.config/umbriel/config.toml`:

```toml
[include]
files = ["shaders/community/border/vitreus-uwu-border/effect.toml"]

[effects]
border = "vitreus-uwu-border"
```

Append the include path to your existing `files` array and merge selectors into existing tables. Including `effect.toml` defines the preset; the selector enables it. [`config.toml`](config.toml) contains the same copyable example.

The [vitreus-uwu-overlay](../../window/vitreus-uwu-overlay/) companion follows the focused border; it is not applied to every window.

The UwU theme's sticker frame: cat ears rising from the two top corners, a grape ring around the perimeter, three twinkling stars along the top edge, whiskers fanning out of the bottom corners and a hard pink offset shadow that diffuses at its outer edge. Geometry follows the Vitreus UwU shell stickers; nothing is painted inside the client hole.

Borders apply to the focused, decorated window. Fullscreen and urgent windows do not display the border effect. The preset's `padding` reserves outward drawing space; the shader measures its geometry in logical pixels from the client hole.

## Theme palette

This preset enables `palette = true` in `effect.toml`. Artwork colours follow
Umbriel's `[colors]` accents, warning, and error colours, while retaining shading
and highlights. Set `palette = false` in that preset to restore the original
colours shown in the preview. For a border with a companion overlay, change
both presets together. Shader colour constants are the fallback colours.

## Configuration options

Edit the existing `[effects.preset."vitreus-uwu-border"]` table in [effect.toml](effect.toml).
The [complete configuration reference](../../README.md#configuration-reference) explains
selection, overrides, and accepted ranges. The values below are this preset's shipped
settings, including defaults for omitted keys.

| TOML setting | Shipped value | What changing it does |
| --- | --- | --- |
| `kind` | `"border"` | Keep this kind: the source implements its `border` entry point. |
| `shader` | `"shader.glsl"` | Loads the source beside this preset; change the path only when using another compatible source. |
| `palette` | `true` | Use theme colours for artwork. Set false to restore the original shader colours. |
| `padding` | `48` | Logical pixels of extra outward drawing space. Reducing it can clip artwork; it is not a painted-width control. |
| `overlay` | `"vitreus-uwu-overlay"` | Names the companion window preset. Remove this key or use an empty string for the outer decoration only. |
| `animated` | `true` | Set false to freeze this border and its attached overlay at time zero. |
| `speed` | `1.0` | Time multiplier: 0.5 halves speed, 2 doubles it, 0 freezes at time zero. Also controls an attached overlay. |

### Keep only the outer border

To remove the artwork over window content, remove `overlay = "vitreus-uwu-overlay"`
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
| `EAR_HALF` | `23.0` | Half of the 46 px ear base. |
| `EAR_H` | `34.0` | How far the ears rise above the top edge. |
| `RING_W` | `5.0` | Grape ring width around the perimeter. |
| `SHADOW_OFF` | `4.5` | Pink shadow offset, right and down. |
| `STAR_GAP` | `44.0` | Spacing between the twinkling stars along the top edge. |

Save and reload; see [reloading edits](../../README.md#reloading-edits).

## Compatibility and cost

Requires Umbriel with the preset effects API introduced in [`512e2fb3`](https://github.com/noctalia-dev/umbriel/commit/512e2fb3). No previous-frame feedback buffers are used; it samples the native ring behind the border (`umbriel_sample`) and the palette. This preset is animated: its shader reads `umbriel_time`, so it requests continuous frames (subject to `effects.max_fps`). Per-pixel cost is bounded and small; no performance benchmark is claimed.

The supplied preview does not verify HDR, rotated outputs or fractional scaling.

## Attribution

Author/contributor: XimoCP. License: [MIT](../../LICENSES/XimoCP-MIT.txt).

Contributed by XimoCP on 2026-12-17.
