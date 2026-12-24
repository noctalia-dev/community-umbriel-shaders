# Speaker Ripple Glass

Mirrored waves bend and colour the scene in response to the 64-band audio spectrum.

![Speaker Ripple Glass over a synthetic sunset](preview.png)

Enable Noctalia’s **Provide Audio to Umbriel** setting or run the
[standalone analyser](../../tools/README.md#standalone-audio-analyser).
The preview uses a synthetic spectrum. Silence or a missing provider leaves
a lightly frosted pane with no coloured waves.

## Use

Requires Umbriel with glass and multipass support (main from `8bcb9198`).
Keep [effect.toml](effect.toml), [01-speaker-field.glsl](01-speaker-field.glsl) and
[02-speaker-glass.glsl](02-speaker-glass.glsl) together. Merge [config.toml](config.toml)
into your configuration and change the example app ID to match a translucent
window. Select `backdrop_effect = "glass.speaker-ripple"` in its window rule.
See [installation and troubleshooting](../README.md#try-one).

## Tuning and cost

Lower `AUDIO_GAIN` from 2.4 in the first pass if loud tracks flatten the response. Raise `NOISE_FLOOR` from 0.008 if quiet passages cause flicker. Reduce `COLOUR_STRENGTH` from 0.70 to soften the colour.

The first pass scans 64 bands per pixel. The second derives the wave slopes and mixes the raw scene with native blur. Spectrum changes drive redraws without a separate animation clock.
Two full-resolution passes per visible pane, with no previous-frame buffers.
The preview is a native Umbriel capture at scale 1. Hardware performance,
HDR, rotated outputs and fractional scaling remain unverified.

Copyright © 2026 Barrulus. Based on the [speaker-ripple window shader](../../window/speaker-ripple/). [MIT licence](../../LICENSES/Barrulus-MIT.txt).
