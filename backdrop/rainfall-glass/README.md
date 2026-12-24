# Rainfall Glass

Sliding droplets leave clear trails through cool condensation.

![Rainfall Glass over a synthetic sunset](preview.png)

## Use

Requires Umbriel with glass and multipass support (main from `8bcb9198`).
Keep [effect.toml](effect.toml), [01-rain-field.glsl](01-rain-field.glsl) and
[02-rain-glass.glsl](02-rain-glass.glsl) together. Merge [config.toml](config.toml)
into your configuration and change the example app ID to match a translucent
window. Select `backdrop_effect = "glass.rainfall"` in its window rule.
See [installation and troubleshooting](../README.md#try-one).

## Tuning and cost

Lower `BUILDUP` from 1 to thin out the small beads, or reduce `REFRACT` from 1.35 to soften each droplet. In the second pass, lower `FOG` from 0.78 to see more detail between trails.

The first pass builds a moving pattern. The second uses it to refract and tint the raw and blurred scene. Native blur adds three downsample levels. Reduce `blur_radius` from 4 in `effect.toml` for lighter frost.
Two full-resolution passes per visible pane, with no previous-frame buffers.
The preview is a native Umbriel capture at scale 1. Hardware performance,
HDR, rotated outputs and fractional scaling remain unverified.

Copyright © 2026 Barrulus. Based on the [rainfall window shader](../../window/rainfall/). [MIT licence](../../LICENSES/Barrulus-MIT.txt).
