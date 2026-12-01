# Christmas Snow

Three sparse layers of snow drift across the whole output. Distant flakes are
small and soft; nearer flakes are larger six-armed crystals. A slight sideways
breeze and gentle rotation keep the movement varied without flashing.

![Christmas Snow in a private Umbriel session](preview.png)

[Four-second motion preview](preview.gif). These are real headless compositor
captures over synthetic content, at scale 1. Desktop appearance and motion approved by the maintainer on 2026-12-01.

## Use

Download [effect.toml](effect.toml), [shader.glsl](shader.glsl), and the [MIT notice](../../LICENSES/Barrulus-MIT.txt). Install under `~/.config/umbriel/shaders/community/screen/christmas-snow/`. See [installation](../../README.md#install).

Merge [config.toml](config.toml) into your Umbriel configuration: append its include path to your existing `[include].files` and set `[effects] screen = "christmas.christmas-snow"`. Merge tables rather than repeating them; including a preset only defines it. Restore your previous selector to disable it.

This affects wallpaper and windows across the whole output, using the screen-effect slot. The cursor image is rendered afterward.

## Tuning

Edit constants near the top of [shader.glsl](shader.glsl):

| Control | Default | Meaning |
| --- | --- | --- |
| `INTENSITY` | `0.65` | Snow strength, from 0 to 1. |
| `DENSITY` | `0.52` | Fraction of occupied particle cells, from 0 to 1. |
| `SPEED` | `1.0` | Falling and breeze speed multiplier; try 0.3–1.5, or zero to freeze. |
| `FLAKE_SCALE` | `1.0` | Flake size multiplier; try 0.7–1.5. Clamped to 0.5–1.5 to preserve the cell margin. |

These are GLSL constants, not TOML parameters. Colours remain wintry rather
than following the desktop palette. Flake dimensions use logical pixels.

## Scope comparison and cost

A [window-only comparison](preview-window-comparison.png) was also rendered.
The screen version was chosen so the snow crosses window boundaries and the
window slot remains available for other effects. The comparison is a preview variant; only the screen preset is packaged here.

Each fragment checks three particle cells, sampling the scene once. Crystal
geometry is evaluated only near an occupied cell's flake. Cell margins and
periodic hashing keep flakes continuous across field boundaries. No previous-frame
feedback buffers or texture assets are used.

Whole-output rendering affects every output pixel and prevents direct scanout
on affected outputs. A warmed llvmpipe check measured median snow draw times of
0.86 ms at 568×328 and 2.37 ms at 1920×1080. These five-draw software measurements
use a constant input texture and exclude compositor overhead; they do not predict
your hardware frame rate. Global `[effects] max_fps` can limit effect-driven frames.

## Validation

Compiled and rendered in Umbriel 0.1.0 (`8449975`), alone and in the prototype collection. Ninety-six supplemental GLES frames cover target sizes,
scale 1/1.5, source alpha, moving snow, and a day-long clock.

Native HDR, output rotation/fractional scaling, prolonged desktop use, and
hardware GPU performance remain unverified.

Original shader by Barrulus.
[MIT license](../../LICENSES/Barrulus-MIT.txt).

Desktop appearance and motion approved by the maintainer on 2026-12-01. Native HDR, rotated/fractionally scaled outputs and hardware performance are not established by the recorded software and headless checks.

On 2026-12-01, the packaged preset compiled and rendered in a private headless session on **Umbriel 0.1.0 (`68b669a`)**. The current PNG was inspected over synthetic light/dark content at scale 1. Installation examples and the combined Christmas configuration pass validation. Desktop motion and appearance were approved by the maintainer on 2026-12-01; historical GIFs show the prototype artwork.
