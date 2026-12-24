# Clear Liquid Glass

A strong bevel folds the scenery inward, with moving bulges and a hint of colour separation.

![Clear Liquid Glass over a synthetic sunset](preview.png)

## Use

Requires Umbriel with glass and multipass support (main from `8bcb9198`).
Keep [effect.toml](effect.toml), [01-blur-x.glsl](01-blur-x.glsl) and
[02-lens.glsl](02-lens.glsl) together. Merge [config.toml](config.toml)
into your configuration and change the example app ID to match a translucent
window. Select `backdrop_effect = "glass.clear-liquid"` in its window rule.
See [installation and troubleshooting](../README.md#try-one).

## Tuning and cost

In the second pass, lower `EDGE_BEND` from 64 logical pixels for a
shallower bevel or reduce `BULGE_BEND` from 38 to soften the drifting bulges.
`TRANSMISSION` defaults to 0.90. Lower it to darken the pane.
Keep `SPACING` equal in both passes (default 1.2 logical pixels).

A five-tap horizontal filter feeds a vertical filter with five taps per colour channel. Native blur is disabled.
Two full-resolution passes per visible pane, with no previous-frame buffers.
The preview is a native Umbriel capture at scale 1. Hardware performance,
HDR, rotated outputs and fractional scaling remain unverified.

Copyright © 2026 Barrulus. [MIT licence](../../LICENSES/Barrulus-MIT.txt).
