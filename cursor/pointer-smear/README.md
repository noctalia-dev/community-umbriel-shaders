# Pointer Smear

Camera-style motion blur for the pointer: fading copies of a pointer shape cover its last 57 milliseconds of fast movement. Slow movement draws nothing.

![Preview of Pointer Smear](preview.png)

Captured from Umbriel over synthetic content during a scripted fast movement, cropped and enlarged three times. The real pointer is not in the capture. `tools/render-preview.py` ends with the pointer at rest, where this effect is invisible.

## Use

Merge [config.toml](config.toml) into your configuration, adjusting the include path to where this folder lives. Including the preset registers it; the `[effects] cursor` selector enables it.

## Tuning

Edit the constants at the top of [shader.glsl](shader.glsl); saving reloads the shader.

| Constant | Default | Meaning |
| --- | --- | --- |
| `POINTER_SHAPE` | `0` | `0` draws a standard black arrow with a white outline, `1` a hollow triangle in the style of the Marathon cursor themes. |
| `POINTER_SIZE` | `24.0` | Set to your `[input.cursor] size`, in logical pixels. |
| `OPACITY` | `0.50` | Strength right behind the pointer, 0 to 1. |
| `TRAIL` | `0.0565` | Seconds of movement covered; use 0.010 to 0.150. |
| `MIN_SPEED` | `1100.0` | Logical pixels per second below which nothing is drawn; `0` always draws. |

`radius = 72` in [effect.toml](effect.toml) pads the path; raise it for pointers larger than about 48 pixels.

## Limitations

Shaders cannot read or hide the cursor image. The smear always uses the shape chosen above, even when the pointer becomes a hand or text beam, and the real pointer stays sharp in front of it.

## Compatibility and cost

Requires `umbriel_pointer_history[8]`. Tested on Umbriel 1.1.0 (`d58c4eb26307`) at scale 1 in SDR, in a headless 60 Hz session; HDR, rotation and fractional scaling are untested. It does not read `umbriel_time` or use feedback buffers, so frames stop being requested about 300 ms after the pointer stops. Pixels near the smear evaluate up to 24 copies per live path segment; GPU cost was not benchmarked. Like other cursor effects it prevents direct scanout on the affected output.

## Attribution

By SKAND9337, under the [MIT license](../../LICENSES/SKAND9337-MIT.txt). The look, fade curve and copy opacity follow [Pointer Afterimage Motion Blur](https://windhawk.net/mods/pointer-afterimage-motion-blur) for Windows by [sidlikesgrapess](https://github.com/sidlikesgrapess/CursorMotionBlur), released under the Unlicense.
