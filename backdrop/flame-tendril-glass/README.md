# Flame Tendril Glass

Amber and red flames flicker along the bottom edge and refract the scene as they climb.

![Flame Tendril Glass over a synthetic sunset](preview.png)

This effect includes flickering light and colour.

## Use

Requires Umbriel with glass and multipass support (main from `8bcb9198`).
Keep [effect.toml](effect.toml), [01-tendril-field.glsl](01-tendril-field.glsl) and
[02-glass-lens.glsl](02-glass-lens.glsl) together. Merge [config.toml](config.toml)
into your configuration and change the example app ID to match a translucent
window. Select `backdrop_effect = "glass.flame-tendril"` in its window rule.
See [installation and troubleshooting](../README.md#try-one).

## Tuning and cost

Lower `FLAME_HEIGHT` from 0.40 in the first pass to keep the flames closer to the bottom. Lower `FLAME_TINT` from 0.58 for less colour or `TENDRIL_BEND` from 30 for gentler distortion.

The first pass builds a moving pattern. The second uses it to refract and tint the raw and blurred scene. Native blur adds three downsample levels. Reduce `blur_radius` from 4 in `effect.toml` for lighter frost.
Two full-resolution passes per visible pane, with no previous-frame buffers.
The preview is a native Umbriel capture at scale 1. Hardware performance,
HDR, rotated outputs and fractional scaling remain unverified.

Copyright © 2026 Barrulus. Based on the [fire-tendrils window shader](../../window/fire-tendrils/). [MIT licence](../../LICENSES/Barrulus-MIT.txt).
