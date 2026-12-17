# Vitreus Cyber Border

A neon HUD frame with corner brackets, a tick ruler and a blinking terminal readout around the focused window.

![Synthetic preview of Vitreus Cyber Border](preview.png)

Preview rendered from this shader over a synthetic desktop sample; it is not a screenshot of a running session. Paired inner overlays are not shown in this preview.

## Use

Download [effect.toml](effect.toml) and [shader.glsl](shader.glsl) using GitHub's **Download raw file** button and save them together in `~/.config/umbriel/shaders/community/border/vitreus-cyber-border/`. Keep the license notice linked below with your files. See [installation](../../README.md#install) for details.

Also download the companion [effect.toml](../../window/vitreus-cyber-overlay/effect.toml) and [shader.glsl](../../window/vitreus-cyber-overlay/shader.glsl) into `~/.config/umbriel/shaders/community/window/vitreus-cyber-overlay/`. This preset includes those files automatically.

Then merge this into `~/.config/umbriel/config.toml`:

```toml
[include]
files = ["shaders/community/border/vitreus-cyber-border/effect.toml"]

[effects]
border = "vitreus-cyber-border"
```

Append the include path to your existing `files` array and merge selectors into existing tables. Including `effect.toml` defines the preset; the selector enables it. [`config.toml`](config.toml) contains the same copyable example.

The [vitreus-cyber-overlay](../../window/vitreus-cyber-overlay/) companion follows the focused border; it is not applied to every window.

The Cyber theme's HUD frame: a compact near-black slab around the window with a ~1 px neon hairline on its outer edge, four L-shaped corner brackets with a soft glow just outside the corners, a ruler of ticks under the bottom edge and a tiny terminal readout with a blinking block cursor at the bottom right. Animated: the readout cycles and the cursor blinks.

Borders apply to the focused, decorated window. Fullscreen and urgent windows do not display the border effect. The preset's `padding` reserves outward drawing space; the shader measures its geometry in logical pixels from the client hole.

## Theme palette

This preset enables `palette = true` in `effect.toml`. Artwork colours follow
Umbriel's `[colors]` accents, warning, and error colours, while retaining shading
and highlights. Set `palette = false` in that preset to restore the original
colours shown in the preview. For a border with a companion overlay, change
both presets together. Shader colour constants are the fallback colours.

## Configuration options

Edit the existing `[effects.preset."vitreus-cyber-border"]` table in [effect.toml](effect.toml).
The [complete configuration reference](../../README.md#configuration-reference) explains
selection, overrides, and accepted ranges. The values below are this preset's shipped
settings, including defaults for omitted keys.

| TOML setting | Shipped value | What changing it does |
| --- | --- | --- |
| `kind` | `"border"` | Keep this kind: the source implements its `border` entry point. |
| `shader` | `"shader.glsl"` | Loads the source beside this preset; change the path only when using another compatible source. |
| `palette` | `true` | Use theme colours for artwork. Set false to restore the original shader colours. |
| `padding` | `32` | Logical pixels of extra outward drawing space. Reducing it can clip artwork; it is not a painted-width control. |
| `overlay` | `"vitreus-cyber-overlay"` | Names the companion window preset. Remove this key or use an empty string for the outer decoration only. |
| `animated` | `true` | Set false to freeze this border and its attached overlay at time zero. |


### Keep only the outer border

To remove the artwork over window content, remove `overlay = "vitreus-cyber-overlay"`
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
| `MT` | `3.5` | Slab margin; the hole edge plus 3.5 lands the hairline. |
| `SR` | `3.0` | Slab corner radius (Cyber corner_rounding 3). |
| `OUTLINE` | `0.5` | Hairline half-width (about 1 px visible with antialiasing). |
| `BR_OFF` | `6.5` | Bracket corner point, outward from the hole. |
| `BR_ARM` | `15.0` | Bracket arm length along each edge. |
| `TICK_START` | `22.5` | First tick, from the left hole corner. |
| `TICK_GAP` | `6.0` | Tick spacing. |
| `GLOW_REACH` | `14.0` | Exterior halo falloff, px from the slab edge. |

Save and reload; see [reloading edits](../../README.md#reloading-edits).

## Compatibility and cost

Requires Umbriel with the preset effects API introduced in [`512e2fb3`](https://github.com/noctalia-dev/umbriel/commit/512e2fb3). No previous-frame feedback buffers are used; it samples the native ring behind the border (`umbriel_sample`) and the palette. This preset is animated: its shader reads `umbriel_time`, so it requests continuous frames (subject to `effects.max_fps`). Per-pixel cost is bounded and small; no performance benchmark is claimed.

The supplied preview does not verify HDR, rotated outputs or fractional scaling.

## Attribution

Author/contributor: XimoCP. License: [MIT](../../LICENSES/XimoCP-MIT.txt).

Contributed by XimoCP on 2026-12-17.
