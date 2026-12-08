# Scratchpad drop

![Scratchpad drop preview](preview.png)

Unrolls scratchpad windows top-to-bottom on show and rolls them back up on hide, while keeping modal dim and blur backdrops free of UV distortion.

## Target and selection

Animation shader for `animation.scratchpad`. Include `effect.toml`, then merge the settings from [config.toml](config.toml) into your Umbriel configuration.

## Configuration options

The example enables `[animation]` and `[animation.scratchpad]` with `260` ms and `easeoutcubic`.

## Cost and limitations

Single texture sample per fragment (zero samples below the wipe edge) with premultiplied alpha preserved. Because `uv` stays fixed, modal `dim` and `blur` backdrops wipe cleanly without stretching or sliding background pixels.

## License

MIT, Copyright (c) 2026 Carlos Ferrabone (broli). Keep [the license notice](../../LICENSES/broli-MIT.txt) with downloaded files.
