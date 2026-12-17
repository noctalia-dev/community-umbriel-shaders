# Crimson Thread

A thin red thread that forms just behind the pointer, swells to about five pixels, then thins and fades within roughly half a second. Recreates a Windows live-wallpaper mouse trail from a screen recording.

![Synthetic preview of Crimson Thread](preview.png)

Rendered by Umbriel over synthetic desktop content with a scripted pointer path; not a live desktop screenshot.

## Use

Merge [config.toml](config.toml) into your configuration, adjusting the include path to where this folder lives. Including the preset registers it; the `[effects] cursor` selector enables it.

## Tuning

Edit the constants at the top of [shader.glsl](shader.glsl); saving reloads the shader.

| Constant | Default | Meaning |
| --- | --- | --- |
| `FADE_IN_START`, `FADE_IN_END` | `0.048`, `0.117` | Gap behind the pointer and time to full strength, in seconds. Use `0.0` and `0.02` to attach the thread to the pointer. |
| `HOLD_END`, `LIFE` | `0.138`, `0.600` | When fading starts and ends, in seconds. Keep `LIFE` below 2. |
| `WIDTH`, `WIDTH_TAIL` | `4.7`, `1.8` | Thickest and thinnest stroke, in logical pixels. |
| `MAX_LENGTH` | `700.0` | Longest trail in logical pixels along the path; its last part thins and fades. |
| `STRENGTH` | `0.93` | Peak opacity, 0 to 1. |
| `LEVEL` | `0.70` | Brightest red reached, 0 to 1. The source wallpaper was dimmed to 70%; use `1.0` for a brighter red. |
| `FADE_CURVE` | `1.4` | 1 fades linearly; higher drops off sooner. |
| `LIGHT_COVER` | `1.0` | Paints over light backgrounds, where added red would be invisible. `0` is purely additive. |

`radius = 64` in [effect.toml](effect.toml) pads the path; raise it if a much larger `WIDTH` gets clipped.

## Compatibility and cost

Requires `umbriel_pointer_path[64]`. Tested on Umbriel 1.1.0 (`d58c4eb26307`) at scale 1 in SDR; HDR, rotation and fractional scaling are untested. It does not read `umbriel_time` or use feedback buffers, so frames stop being requested about two seconds after the pointer stops. Like other cursor effects it prevents direct scanout on the affected output.

## Attribution

By SKAND9337, under the [MIT license](../../LICENSES/SKAND9337-MIT.txt). Path traversal adapted from Umbriel's bundled `trail-path` shader by Noctalia, under the [Noctalia MIT license](../../LICENSES/Noctalia-MIT.txt).
