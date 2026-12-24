# Rorschach Glass

Mirrored pools of dark glass split and rejoin, bending the background along their rims.

![Rorschach Glass over a synthetic sunset](preview.png)

## Use

Requires Umbriel with glass and multipass support (main from `8bcb9198`).
Keep [effect.toml](effect.toml), [01-blot-field.glsl](01-blot-field.glsl) and
[02-blot-glass.glsl](02-blot-glass.glsl) together. Merge [config.toml](config.toml)
into your configuration and change the example app ID to match a translucent
window. Select `backdrop_effect = "glass.rorschach"` in its window rule.
See [installation and troubleshooting](../README.md#try-one).

## Tuning and cost

Reduce `MORPH` from 0.55 in the first pass to slow the changing shape. Raise `BLOT_TRANSMISSION` from 0.38 to lighten the pools or lower `BLOT_BEND` from 38 to flatten their edges.

The first pass builds a moving pattern. The second uses it to refract and tint the raw and blurred scene. Native blur adds three downsample levels. Reduce `blur_radius` from 4 in `effect.toml` for lighter frost.
Two full-resolution passes per visible pane, with no previous-frame buffers.
The preview is a native Umbriel capture at scale 1. Hardware performance,
HDR, rotated outputs and fractional scaling remain unverified.

Copyright © 2026 Barrulus. Based on the [rorschach2 window shader](../../window/rorschach2/). [MIT licence](../../LICENSES/Barrulus-MIT.txt).
