# Snowflake Trail

Small six-armed ice crystals drift down from the pointer's recent path, mixed
with occasional gold sparks. A subtle blue outline keeps flakes visible over
light content. Particles rotate slowly, leave a clear space around the pointer,
and fade after movement stops.

![Snowflake Trail in a headless compositor](preview.png)

[Animated preview showing movement and rest](preview.gif). Captured from Umbriel
over synthetic content; Desktop appearance and motion approved by the maintainer on 2026-12-01.

## Use

Download [effect.toml](effect.toml), [shader.glsl](shader.glsl), and the [MIT notice](../../LICENSES/Barrulus-MIT.txt). Install under `~/.config/umbriel/shaders/community/cursor/snowflake-trail/`. See [installation](../../README.md#install).

Merge [config.toml](config.toml) into your Umbriel configuration: append its include path to your existing `[include].files` and set `[effects] cursor = "christmas.snowflake-trail"`. Merge tables rather than repeating them; including a preset only defines it. Restore your previous selector to disable it.

This decorates the scene around the pointer; it does not replace the cursor image.

## Tuning

Edit constants near the top of [shader.glsl](shader.glsl):

| Control | Default | Meaning |
| --- | --- | --- |
| `TRAIL_LIFE` | `1.65` | Particle lifetime in seconds; try 0.8–1.8, below the two-second history limit. |
| `FLAKE_SIZE` | `6.5` | Maximum arm length in logical pixels; try 4–9. |
| `FALL_SPEED` | `16.0` | Downward drift in logical pixels per second; try 0–20. |
| `DENSITY` | `0.55` | Fraction of eligible motion samples emitting a particle, from 0 to 1. |
| `INTENSITY` | `0.9` | Particle opacity, from 0 to 1. |

[effect.toml](effect.toml) reserves a `radius` of 64 logical pixels around the
retained path. This accommodates the documented tuning ranges. Increasing size,
drift, or lifetime beyond those ranges may need a larger radius to avoid clipping.
The controls above are GLSL constants, not TOML parameters.

## Compatibility and cost

Requires `umbriel_pointer_path[64]`, with sample ages and stable birth phases.
Previously compiled and rendered with Umbriel 0.1.0 (`8449975`). A native movement/rest recording verifies expiry restores the baseline. 432 software GLES frames cover histories, jumps, edges, scale and alpha.

The shader checks at most 64 retained samples and computes crystal geometry only
near an eligible particle. It ignores stationary segments and jumps over 180
logical pixels between samples. Very fast motion can therefore leave deliberate
gaps. A small emission delay avoids particles following the mutable newest sample.

Source alpha is preserved. No feedback buffers or continuous `umbriel_time`
clock are used; motion history drives the fade and expires when idle. The drawn
rectangle follows the retained path, so long sweeps increase the shaded area.
Hardware performance has not been measured.

Original shader by Barrulus.
[MIT license](../../LICENSES/Barrulus-MIT.txt).

Desktop appearance and motion approved by the maintainer on 2026-12-01. Native HDR, rotated/fractionally scaled outputs and hardware performance are not established by the recorded software and headless checks.

On 2026-12-01, the packaged preset compiled and rendered in a private headless session on **Umbriel 0.1.0 (`68b669a`)**. The current PNG was inspected over synthetic light/dark content at scale 1. Installation examples and the combined Christmas configuration pass validation. Desktop motion and appearance were approved by the maintainer on 2026-12-01; historical GIFs show the prototype artwork.
