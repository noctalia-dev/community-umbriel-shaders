# Vitreus Paper Overlay

Edge wear, fibres, stains and washi tape continuing the worn Paper sheet inside the window, companion to the Vitreus Paper border.

![Synthetic preview of Vitreus Paper Overlay](preview.png)

Preview rendered from this shader over a synthetic desktop sample; it is not a screenshot of a running session.

## Use

Download [effect.toml](effect.toml) and [shader.glsl](shader.glsl) using GitHub's **Download raw file** button and save them together in `~/.config/umbriel/shaders/community/window/vitreus-paper-overlay/`. Keep the license notice linked below with your files. See [installation](../../README.md#install) for details.

Then merge this into `~/.config/umbriel/config.toml`:

```toml
[include]
files = ["shaders/community/window/vitreus-paper-overlay/effect.toml"]

[effects]
window = "vitreus-paper-overlay"
```

Append the include path to your existing `files` array and merge selectors into existing tables. Including `effect.toml` defines the preset; the selector enables it. [`config.toml`](config.toml) contains the same copyable example.

Normally this is included automatically by its matching border preset. Selecting it as a window effect, as above, applies it to every window.

The inner half of the one sheet: a light 5% wash of the window-background paper colour unites the content with the sheet, then the same brown edge wear, fibres, soft mottling and stains as the border continue inward from the window edge, and the two washi tape strips continue over the top corners. The worn band crosses the seam without a step; source alpha is preserved and text stays legible.

## Theme palette

This preset enables `palette = true` in `effect.toml`. Artwork colours follow
Umbriel's `[colors]` accents, warning, and error colours, while retaining shading
and highlights. Set `palette = false` in that preset to restore the original
colours shown in the preview. For a border with a companion overlay, change
both presets together. Shader colour constants are the fallback colours.

## Configuration options

Edit the existing `[effects.preset."vitreus-paper-overlay"]` table in [effect.toml](effect.toml).
The [complete configuration reference](../../README.md#configuration-reference) explains
selection, overrides, and accepted ranges.

| TOML setting | Shipped value | What changing it does |
| --- | --- | --- |
| `kind` | `"window"` | Keep this kind: the source implements its `window` entry point. |
| `shader` | `"shader.glsl"` | Loads the source beside this preset; change the path only when using another compatible source. |
| `palette` | `true` | Use theme colours for artwork. Set false to restore the original shader colours. |

### Shader controls

Edit these values in [shader.glsl](shader.glsl), not in TOML. `#define` is
active GLSL code; comments use `//` or `/* ... */`. Start with small changes
and keep paired shaders in sync.

| GLSL control | Shipped value | Visual effect |
| --- | --- | --- |
| `B` | `2.0` | Clean margin outside the hole enclosing its corners. |
| `SR` | `6.0` | Corner rounding (Paper corner_rounding 6). |
| `ROT_L` | `-0.13963` | Left tape rotation (-8 degrees). |
| `ROT_R` | `-0.03491` | Right tape rotation (-2 degrees). |

Save and reload; see [reloading edits](../../README.md#reloading-edits).

## Compatibility and cost

Requires Umbriel with the preset effects API introduced in [`512e2fb3`](https://github.com/noctalia-dev/umbriel/commit/512e2fb3). No previous-frame feedback buffers are used; the shader samples the composited window framebuffer (`umbriel_sample`) and the palette. Its timing follows the border preset's clock. Per-pixel cost is bounded and small; no performance benchmark is claimed.

The supplied preview does not verify HDR, rotated outputs or fractional scaling.

## Attribution

Author/contributor: XimoCP. License: [MIT](../../LICENSES/XimoCP-MIT.txt).

Contributed by XimoCP on 2026-12-17.
