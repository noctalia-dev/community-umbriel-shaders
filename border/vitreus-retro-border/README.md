# Vitreus Retro Border

Moulded putty plastic, a deep offset shadow and a red console tab around the focused window.

![Synthetic preview of Vitreus Retro Border](preview.png)

Preview rendered from this shader over a synthetic desktop sample; it is not a screenshot of a running session. Paired inner overlays are not shown in this preview.

## Use

Download [effect.toml](effect.toml) and [shader.glsl](shader.glsl) using GitHub's **Download raw file** button and save them together in `~/.config/umbriel/shaders/community/border/vitreus-retro-border/`. Keep the license notice linked below with your files. See [installation](../../README.md#install) for details.

Also download the companion [effect.toml](../../window/vitreus-retro-overlay/effect.toml) and [shader.glsl](../../window/vitreus-retro-overlay/shader.glsl) into `~/.config/umbriel/shaders/community/window/vitreus-retro-overlay/`. This preset includes those files automatically.

Then merge this into `~/.config/umbriel/config.toml`:

```toml
[include]
files = ["shaders/community/border/vitreus-retro-border/effect.toml"]

[effects]
border = "vitreus-retro-border"
```

Append the include path to your existing `files` array and merge selectors into existing tables. Including `effect.toml` defines the preset; the selector enables it. [`config.toml`](config.toml) contains the same copyable example.

The [vitreus-retro-overlay](../../window/vitreus-retro-overlay/) companion follows the focused border; it is not applied to every window.

The Retro theme's cassette frame: moulded putty plastic with a lit lip on the top-left, a thin accent-coloured edge line, a hard offset shadow in deep ink, and the console's accent tab protruding above the top edge near the left. The frame fill takes the palette's window-background slot so it matches the app window.

Borders apply to the focused, decorated window. Fullscreen and urgent windows do not display the border effect. The preset's `padding` reserves outward drawing space; the shader measures its geometry in logical pixels from the client hole.

## Theme palette

This preset enables `palette = true` in `effect.toml`. Artwork colours follow
Umbriel's `[colors]` accents, warning, and error colours, while retaining shading
and highlights. Set `palette = false` in that preset to restore the original
colours shown in the preview. For a border with a companion overlay, change
both presets together. Shader colour constants are the fallback colours.

## Configuration options

Edit the existing `[effects.preset."vitreus-retro-border"]` table in [effect.toml](effect.toml).
The [complete configuration reference](../../README.md#configuration-reference) explains
selection, overrides, and accepted ranges. The values below are this preset's shipped
settings, including defaults for omitted keys.

| TOML setting | Shipped value | What changing it does |
| --- | --- | --- |
| `kind` | `"border"` | Keep this kind: the source implements its `border` entry point. |
| `shader` | `"shader.glsl"` | Loads the source beside this preset; change the path only when using another compatible source. |
| `palette` | `true` | Use theme colours for artwork. Set false to restore the original shader colours. |
| `padding` | `32` | Logical pixels of extra outward drawing space. Reducing it can clip artwork; it is not a painted-width control. |
| `overlay` | `"vitreus-retro-overlay"` | Names the companion window preset. Remove this key or use an empty string for the outer decoration only. |
| `animated` | `false` | Freezes this border and its attached overlay at time zero; the shader is static. |


### Keep only the outer border

To remove the artwork over window content, remove `overlay = "vitreus-retro-overlay"`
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
| `MT` | `3.5` | Slab margin; the hole edge plus 3.5 lands the 1 px edge line. |
| `SR` | `3.0` | Outer corner radius (square-ish, retro rounding 3). |
| `SHX` | `4.5` | Hard shadow offset, right. |
| `SHY` | `5.5` | Hard shadow offset, down. |
| `TAB_X` | `44.0` | Tab left edge, from the hole's left corner. |
| `TAB_W` | `72.0` | Tab width. |
| `TAB_TOP` | `14.0` | How far the tab protrudes above the top edge. |

Save and reload; see [reloading edits](../../README.md#reloading-edits).

## Compatibility and cost

Requires Umbriel with the preset effects API introduced in [`512e2fb3`](https://github.com/noctalia-dev/umbriel/commit/512e2fb3). No previous-frame feedback buffers are used; it samples the native ring behind the border (`umbriel_sample`) and the palette. This preset is static: its shader does not read `umbriel_time` and redraws only when damaged. Per-pixel cost is bounded and small; no performance benchmark is claimed.

The supplied preview does not verify HDR, rotated outputs or fractional scaling.

## Attribution

Author/contributor: XimoCP. License: [MIT](../../LICENSES/XimoCP-MIT.txt).

Contributed by XimoCP on 2026-12-17.
