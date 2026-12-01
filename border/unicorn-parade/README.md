# Unicorn Parade

Three little white unicorns gallop clockwise around the window, wearing red
scarves and rainbow manes and tails. Gold horns lead the way. Little pastel gas explosions burst out behind them,
expand into soft clouds, and gather into red/green ribbon-wrapped presents.
Presents tumble alternately inward and outward, settle on either side of a
narrow rainbow ribbon along the actual border, then fade away. The unicorns
straddle the edge with their legs and hooves on the outside of the ribbon.

![Unicorn Parade](preview.png)

[Eight-second motion preview](preview.gif). These are real headless Umbriel
captures over synthetic light/dark content, not the personal desktop.

## Use

Download [effect.toml](effect.toml), [shader.glsl](shader.glsl), and the [MIT notice](../../LICENSES/Barrulus-MIT.txt). Install under `~/.config/umbriel/shaders/community/border/unicorn-parade/`. See [installation](../../README.md#install).

Merge [config.toml](config.toml) into your Umbriel configuration: append its include path to your existing `[include].files` and set `[effects] border = "christmas.unicorn-parade"`. Merge tables rather than repeating them; including a preset only defines it. Restore your previous selector to disable it.

Also install the [companion overlay](../../window/unicorn-parade-overlay/) in the corresponding `window/unicorn-parade-overlay/` directory. The border includes it automatically; preserve the relative directory layout. Do not select the companion as a standalone window effect. It follows border eligibility and clock (including unfocused windows when `[effects] border_unfocused = true`), disappears in fullscreen, and can coexist with an independent window effect.

Artwork reaches up to **30 logical pixels inward** and **22 outward** and may overlap controls or text near the edge. Outside pixels can be clipped at output boundaries. Window layout and hit testing are unchanged.

## Tuning

In `effect.toml`, `speed = 0.5` halves the entire animation speed, and
`animated = false` freezes it at time zero. The fixed Christmas colours do not
use the theme palette. No compositor light is enabled.

Edit the shared constants in [shader.glsl](shader.glsl) and the matching companion shader together.

Shared artwork controls:

| Constant | Default | Meaning |
| --- | --- | --- |
| `RUN_SPEED` | `105.0` | Logical pixels travelled per shader second. Keep positive. |
| `DROP_INTERVAL` | `0.42` | Shader seconds between decorations per unicorn. Keep positive. |
| `DROP_LIFETIME` | `4.6` | Lifetime in shader seconds; keep at most `11 * DROP_INTERVAL`. |
| `UNICORN_SCALE` | `0.65` | Character and gift size; use 0.5–0.65 with the shipped reach. |
| `HOOF_OUTSET` | `8.0` | Hoof track distance outside the client edge, scaled down on small windows. |
| `INNER_REACH` | `30.0` | Maximum inward reach in logical pixels. |
| `OUTER_REACH` | `22.0` | Maximum outward reach; keep preset padding at least this large. |

Three unicorns and at most 33 drops are evaluated with bounds checks. Each
young drop has six soft gas lobes which dissolve as its present appears over
roughly 0.35–0.9 shader seconds; presents fade over their final second.
Small windows automatically shrink the artwork. Motion is procedural, with no
external textures or previous-frame buffers. The border and companion passes cost
more than a plain border; GPU performance has not been benchmarked.

## Validation

Previously validated on 2026-10-27 with **Umbriel 0.1.0 (`3667399`)**. The standalone activation example passed configuration validation.

The checks cover border/companion compilation, visible motion, unchanged central content and
fullscreen gating at 960×640, 400×640 and 320×240 outputs, with 10/28/0-pixel
corners respectively. The landscape capture records 96 frames at 12 fps. A separate
[maximized-window capture](preview-edge.png) verifies visible bottom-edge artwork
and unchanged central content with the window close to the output edges.
[Portrait](preview-400x640.png) and [small](preview-320x240.png) captures show
the other shapes. Native fractional scaling, rotated outputs, HDR, long-running
clock precision, hardware cost and prolonged desktop use remain unverified.
Requires Umbriel's preset border API; no newer optional shader inputs are used.


## Attribution

Original procedural artwork by Barrulus, under the
[MIT license](../../LICENSES/Barrulus-MIT.txt). Rounded perimeter
geometry adapted from Barrulus's Diya Lights. No external artwork is used.

Desktop appearance and motion approved by the maintainer on 2026-12-01. Native HDR, rotated/fractionally scaled outputs and hardware performance are not established by the recorded software and headless checks.

On 2026-12-01, the packaged preset compiled and rendered in a private headless session on **Umbriel 0.1.0 (`68b669a`)**. The current PNG was inspected over synthetic light/dark content at scale 1. Installation examples and the combined Christmas configuration pass validation. Desktop motion and appearance were approved by the maintainer on 2026-12-01; historical GIFs show the prototype artwork.
