# Ripple Drops Glass

Seven overlapping ripple patterns bend the scene into broad rings with pale blue crests.

![Ripple Drops Glass over a synthetic sunset](preview.png)

## Use

Requires Umbriel with glass and multipass support (main from `8bcb9198`).
Keep [effect.toml](effect.toml), [01-ripple-field.glsl](01-ripple-field.glsl) and
[02-ripple-glass.glsl](02-ripple-glass.glsl) together. Merge [config.toml](config.toml)
into your configuration and change the example app ID to match a translucent
window. Select `backdrop_effect = "glass.ripple-drops"` in its window rule.
See [installation and troubleshooting](../README.md#try-one).

## Tuning and cost

In the first pass, try `DROP_COUNT = 4` for fewer ripples or reduce `RIPPLE_BEND` from 20 to 10 for less distortion. Increase `WAVELENGTH` from 28 logical pixels to spread out the crests.

The first pass builds a moving pattern. The second uses it to refract and tint the raw and blurred scene. Native blur adds three downsample levels. Reduce `blur_radius` from 4 in `effect.toml` for lighter frost.
Two full-resolution passes per visible pane, with no previous-frame buffers.
The preview is a native Umbriel capture at scale 1. Hardware performance,
HDR, rotated outputs and fractional scaling remain unverified.

Copyright © 2026 Barrulus. Based on the [ripple-drops window shader](../../window/ripple-drops/). [MIT licence](../../LICENSES/Barrulus-MIT.txt).
