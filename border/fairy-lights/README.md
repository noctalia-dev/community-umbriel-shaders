# Fairy Lights

A green cable carrying red, green, and warm-gold bulbs around the focused
window. Each bulb twinkles gently in place. Artwork stays outside the client
area and follows rounded corners without stretching the bulbs.

![Fairy Lights in a headless compositor](preview.png)

[Animated preview](preview.gif). Captured from Umbriel over synthetic content;
Desktop appearance and motion approved by the maintainer on 2026-12-01.

## Use

Download [effect.toml](effect.toml), [shader.glsl](shader.glsl), and the [MIT notice](../../LICENSES/Barrulus-MIT.txt). Install under `~/.config/umbriel/shaders/community/border/fairy-lights/`. See [installation](../../README.md#install).

Merge [config.toml](config.toml) into your Umbriel configuration: append its include path to your existing `[include].files` and set `[effects] border = "christmas.fairy-lights"`. Merge tables rather than repeating them; including a preset only defines it. Restore your previous selector to disable it.

## Tuning

Edit constants near the top of [shader.glsl](shader.glsl):

| Control | Default | Meaning |
| --- | --- | --- |
| `BULB_SPACING` | `28.0` | Approximate logical pixels between bulbs; try 20–40. |
| `INTENSITY` | `0.95` | Artwork opacity, from 0 to 1. |
| `TWINKLE` | `0.28` | Gentle brightness variation, from 0 to 1; zero gives steady lights. |
| `WARM_WHITE` | `false` | Set `true` to use warm white for every bulb. |
| `PADDING` | `24.0` | Allocation constant; keep equal to preset `padding`. Keep 24 for the current artwork. |
| `USE_PALETTE` | `false` | Set `true` to use umbriels pallet as colour source for the bulbs. |
| `WARMTH` | `0.0` | Adjust the colour temperature to make it warmer and more cozy. |

The preset's `speed` controls twinkle rate; `animated = false` freezes it.
These are supported border settings in [effect.toml](effect.toml). The seasonal
colours are fixed rather than following the desktop palette.

![Warm white variant](preview-warm-white.png)

The warm-white preview was rendered from a temporary copy with `WARM_WHITE = true`;
the shipped shader keeps the multicolour default.

## Compatibility and cost

Previously compiled and rendered with Umbriel 0.1.0 (`8449975`), including a warm-white variant. Native captures verify twinkling and unchanged client content; 216 software GLES frames check geometry, alpha, scale and long clocks. The preset requires the border
hole/radius API and padding support. It applies to the focused, decorated,
non-fullscreen window, subject to Umbriel's border eligibility rules.

The shader evaluates three nearby bulbs per fragment, reserves 24 logical
pixels beyond the native border, and requests animation frames for twinkling.
No feedback buffers, companion overlays, or native border-light passes are used.
Hardware performance has not been measured.

Original artwork by Barrulus. Rounded-perimeter mapping
adapted from Barrulus's Ghostly Tear Border.
[MIT license](../../LICENSES/Barrulus-MIT.txt).

Desktop appearance and motion approved by the maintainer on 2026-12-01. Native HDR, rotated/fractionally scaled outputs and hardware performance are not established by the recorded software and headless checks.

On 2026-12-01, the packaged preset compiled and rendered in a private headless session on **Umbriel 0.1.0 (`68b669a`)**. The current PNG was inspected over synthetic light/dark content at scale 1. Installation examples and the combined Christmas configuration pass validation. Desktop motion and appearance were approved by the maintainer on 2026-12-01; historical GIFs show the prototype artwork.
