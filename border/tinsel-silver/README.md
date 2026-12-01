# Silver Tinsel

A dense band of crinkled metallic foil surrounds the focused window. Short,
overlapping strips create a tangled garland; slow highlights move across the
fixed foil. A matching companion overlay carries the fringe eight logical
pixels into the window, keeping the central content clear.

![Silver Tinsel with its inner overlay](preview.png)

[Five-second motion preview](preview.gif). These are native headless Umbriel
captures over synthetic light and dark content. Desktop appearance and motion approved by the maintainer on 2026-12-01.

## Use

Download [effect.toml](effect.toml), [shader.glsl](shader.glsl), and the [MIT notice](../../LICENSES/Barrulus-MIT.txt). Install under `~/.config/umbriel/shaders/community/border/tinsel-silver/`. See [installation](../../README.md#install).

Merge [config.toml](config.toml) into your Umbriel configuration: append its include path to your existing `[include].files` and set `[effects] border = "christmas.tinsel-silver"`. Merge tables rather than repeating them; including a preset only defines it. Restore your previous selector to disable it.

Also install the [companion overlay](../../window/tinsel-silver-overlay/) in the corresponding `window/tinsel-silver-overlay/` directory. The border includes it automatically; preserve the relative directory layout. Do not select the companion as a standalone window effect. It follows border eligibility and clock (including unfocused windows when `[effects] border_unfocused = true`), disappears in fullscreen, and can coexist with an independent window effect.

## Tuning

Edit the constants in [shader.glsl](shader.glsl) and the matching companion shader together, keeping their artwork aligned. The gold and silver variants share geometry.

| Control | Default | Meaning |
| --- | --- | --- |
| `INTENSITY` | `0.96` | Opacity, from 0 to 1. |
| `STRAND_SPACING` | `1.65` | Logical pixels between foil roots; try 1.5–2.2. |
| `SHIMMER_SPEED` | `0.7` | Highlight rate; zero freezes the metallic highlights. |
| `INNER_REACH` | `8.0` | Inner clipping limit; keep 8 for the current geometry. |
| `OUTER_REACH` | `17.0` | Outer clipping limit; keep 17 for the current geometry and below padding. |

The border preset reserves 20 logical pixels of padding. Its `speed` and
`animated` settings control the border and companion clock together. Colours
are fixed silver tones, independent of your theme palette.

## Validation and cost

Tested with **Umbriel 0.1.0 (`8449975`)**. Both shaders compile and render
as a pair; a 60-frame native recording checks shimmer. The centre matches the
disabled-effect baseline pixel for pixel. Fullscreen captures match the
disabled-effect frame, verifying that the companion disappears too.

Across both colour variants, 720 supplemental software GLES frames check
square/rounded/asymmetric corners, small/landscape/portrait targets, border
widths 1/6, scale 1/1.5, source transparency, and time including a day-long clock.
Checks confirm premultiplication, preserved overlay alpha, bounded outer
artwork, an eight-pixel inner limit, and a fixed foil silhouette while lighting
changes.

The local material evaluates 17 nearby foil roots with three short strips
per root. Pixels beyond its narrow fringe return early. The companion adds
one window pass for the eligible focused window; no feedback buffers or native
border-light passes are used. Native HDR, rotated/fractionally scaled outputs,
hardware performance, and extended desktop use remain unverified.

Original artwork by Barrulus. Rounded perimeter mapping
adapted from Barrulus's Ghostly Tear Border.
[MIT license](../../LICENSES/Barrulus-MIT.txt).

Desktop appearance and motion approved by the maintainer on 2026-12-01. Native HDR, rotated/fractionally scaled outputs and hardware performance are not established by the recorded software and headless checks.

On 2026-12-01, the packaged preset compiled and rendered in a private headless session on **Umbriel 0.1.0 (`68b669a`)**. The current PNG was inspected over synthetic light/dark content at scale 1. Installation examples and the combined Christmas configuration pass validation. Desktop motion and appearance were approved by the maintainer on 2026-12-01; historical GIFs show the prototype artwork.
