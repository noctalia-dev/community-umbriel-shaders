# Grey Smoke Glass

Rolling grey smoke softens the scene and bends straight lines as it rises.

![Grey Smoke Glass over a synthetic sunset](preview.png)

## Use

Requires Umbriel with glass and multipass support (main from `8bcb9198`).
Keep [effect.toml](effect.toml), [01-cloud-field.glsl](01-cloud-field.glsl) and
[02-glass-lens.glsl](02-glass-lens.glsl) together. Merge [config.toml](config.toml)
into your configuration and change the example app ID to match a translucent
window. Select `backdrop_effect = "glass.grey-smoke"` in its window rule.
See [installation and troubleshooting](../README.md#try-one).

## Tuning and cost

Lower `CHURN` from 0.38 in the first pass to slow the smoke. Raise `TRANSMISSION` from 0.84 towards 1 for a brighter scene.

The first pass builds a moving pattern. The second uses it to refract and tint the raw and blurred scene. Native blur adds three downsample levels. Reduce `blur_radius` from 4 in `effect.toml` for lighter frost.
Two full-resolution passes per visible pane, with no previous-frame buffers.
The preview is a native Umbriel capture at scale 1. Hardware performance,
HDR, rotated outputs and fractional scaling remain unverified.

Copyright © 2026 Barrulus. Based on the [rolling-clouds window shader](../../window/rolling-clouds/). [MIT licence](../../LICENSES/Barrulus-MIT.txt).
