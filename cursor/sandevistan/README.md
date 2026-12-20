# Sandevistan

Fast movement leaves crisp, frozen copies of the pointer. Each copy keeps the colour it was made with, and the colour drifts from cyan through blue, purple, red, amber, lime and green under a murky green filter. Inspired by the afterimages in *Cyberpunk: Edgerunners* and *Cyberpunk 2077*; unofficial, and drawn entirely in code.

![Preview of Sandevistan](preview.png)

Captured from Umbriel over synthetic content during a scripted fast movement, cropped and enlarged twice. The real pointer is not in the capture.

## Use

Merge [config.toml](config.toml) into your configuration, adjusting the include path to where this folder lives. Including the preset registers it; the `[effects] cursor` selector enables it.

## Tuning

Edit the constants at the top of [shader.glsl](shader.glsl); saving reloads the shader.

| Constant | Default | Meaning |
| --- | --- | --- |
| `POINTER_SHAPE` | `0` | `0` draws a standard arrow, `1` a hollow triangle in the style of the Marathon cursor themes. |
| `POINTER_SIZE` | `24.0` | Set to your `[input.cursor] size`, in logical pixels. |
| `LIFE`, `HOLD` | `0.90`, `0.55` | Seconds a copy lasts, and the fraction of that before it starts dissolving. Keep `LIFE` below 2. |
| `MAX_LENGTH` | `600.0` | Longest trail in logical pixels along the path; the last third fades. |
| `OPACITY`, `FILL` | `0.90`, `0.55` | Strength of the copies, and how brightly their inside is tinted. |
| `SPACING` | `20.0` | Logical pixels between copies; they spread out above eight per path segment. |
| `MIN_SPEED` | `450.0` | Logical pixels per second below which nothing is left behind. |
| `GREEN_FILTER` | `0.50` | `0` keeps the clean palette, higher values are murkier and greener. |
| `COLOUR_CYCLE` | `60.0 / 92.0` | Seconds per trip through the palette. Must divide 60 evenly, or the colour jumps once a minute. |

`radius = 72` in [effect.toml](effect.toml) pads the path; raise it for pointers larger than about 48 pixels.

## Limitations

Shaders cannot read the cursor image, so copies always use the shape chosen above, even when the pointer becomes a hand or text beam. Copies in the newest path segment can shift by a few pixels once, when that segment is completed.

## Compatibility and cost

Requires `umbriel_pointer_path[64]`. Tested on Umbriel 1.1.0 (`d58c4eb26307`) at scale 1 in SDR; HDR, rotation and fractional scaling are untested. It does not read `umbriel_time` or use feedback buffers, so frames stop being requested about two seconds after the pointer stops. Pixels near the trail evaluate up to eight copies per live path segment; GPU cost was not benchmarked. Like other cursor effects it prevents direct scanout on the affected output.

## Attribution

By SKAND9337, under the [MIT license](../../LICENSES/SKAND9337-MIT.txt).
