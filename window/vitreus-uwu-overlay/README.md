# Vitreus UwU Overlay

Bobbing hearts and a grape-outlined paw trail inside the window, companion to the Vitreus UwU border.

![Synthetic preview of Vitreus UwU Overlay](preview.png)

Preview rendered from this shader over a synthetic desktop sample; it is not a screenshot of a running session.

## Use

Download [effect.toml](effect.toml) and [shader.glsl](shader.glsl) using GitHub's **Download raw file** button and save them together in `~/.config/umbriel/shaders/community/window/vitreus-uwu-overlay/`. Keep the license notice linked below with your files. See [installation](../../README.md#install) for details.

Then merge this into `~/.config/umbriel/config.toml`:

```toml
[include]
files = ["shaders/community/window/vitreus-uwu-overlay/effect.toml"]

[effects]
window = "vitreus-uwu-overlay"
```

Append the include path to your existing `files` array and merge selectors into existing tables. Including `effect.toml` defines the preset; the selector enables it. [`config.toml`](config.toml) contains the same copyable example.

Normally this is included automatically by its matching border preset. Selecting it as a window effect, as above, applies it to every window.

The inner-window half of the UwU frame: two hearts bobbing in the bottom-left corner and a trail of three paw prints in the bottom-right corner, painted over the window content with grape outlines. Everything else passes the sampled window pixels through untouched.

## Theme palette

This preset enables `palette = true` in `effect.toml`. Artwork colours follow
Umbriel's `[colors]` accents, warning, and error colours, while retaining shading
and highlights. Set `palette = false` in that preset to restore the original
colours shown in the preview. For a border with a companion overlay, change
both presets together. Shader colour constants are the fallback colours.

## Configuration options

Edit the existing `[effects.preset."vitreus-uwu-overlay"]` table in [effect.toml](effect.toml).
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
| `GRAPH` | `vec3(0.153, 0.102, 0.369)` | Grape outline fallback colour (#271a5e). |
| `PINK` | `vec3(1.0, 0.561, 0.784)` | Paw fill fallback colour (#ff8fc8). |
| `ROSE` | `vec3(1.0, 0.431, 0.706)` | First heart fallback colour (#ff6eb4). |
| `LILAC` | `vec3(0.714, 0.612, 1.0)` | Second heart fallback colour (#b69cff). |

Save and reload; see [reloading edits](../../README.md#reloading-edits).

## Compatibility and cost

Requires Umbriel with the preset effects API introduced in [`512e2fb3`](https://github.com/noctalia-dev/umbriel/commit/512e2fb3). No previous-frame feedback buffers are used; the shader samples the composited window framebuffer (`umbriel_sample`) and the palette. Its timing follows the border preset's clock. Per-pixel cost is bounded and small; no performance benchmark is claimed.

The supplied preview does not verify HDR, rotated outputs or fractional scaling.

## Attribution

Author/contributor: XimoCP. License: [MIT](../../LICENSES/XimoCP-MIT.txt).

Contributed by XimoCP on 2026-12-17.
