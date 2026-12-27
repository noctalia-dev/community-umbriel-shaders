# Focus

Opening windows fade in from a soft blur and come into focus; closing windows blur out and fade away. Ported from the Focus effect in [Burn-My-Windows](https://github.com/Schneegans/Burn-My-Windows).

![Preview of Focus](preview.png)

One intermediate frame of an opening (progress 0.45), captured from a private headless Umbriel session over synthetic content.

## Use

Download [effect.toml](effect.toml) and [shader.glsl](shader.glsl) using GitHub’s **Download raw file** button and save them together in `~/.config/umbriel/shaders/community/animation/focus/`. Keep the license notice linked below with your files. See [installation](../../README.md#install) for details.

Then merge this into `~/.config/umbriel/config.toml`:

```toml
[include]
files = ["shaders/community/animation/focus/effect.toml"]

[animation]
enabled = true

[animation.windows_in]
enabled = true
effect = "focus"
duration_ms = 500
curve = "linear"

[animation.windows_out]
enabled = true
effect = "focus"
duration_ms = 500
curve = "linear"
```

Append the include path to your existing `files` array and merge selectors into existing tables. [`config.toml`](config.toml) contains the same example.

The example uses the original Burn-My-Windows timing. The shader applies its own easing, so `linear` is the best starting point. Other timings to try:

| Variation | Opening | Closing | Curve |
| --- | --- | --- | --- |
| Snappier | `350` ms | `250` ms | `"linear"` |
| Cinematic focus pull | `1500` ms | `1500` ms | `"easeinout"` |

`easeinout` adds a second easing on top of the shader's, so with the cinematic timing an opening window stays invisible for roughly the first quarter of the animation.

## Shader controls

Edit these values in [shader.glsl](shader.glsl), not in TOML.

| GLSL control | Shipped value | Visual effect |
| --- | --- | --- |
| `BLUR_RADIUS` | `80.0` | Blur radius in logical pixels when fully out of focus. Try 8–80. |
| `BLUR_SAMPLES` | `64` | Texture samples per pixel. More is smoother and costs more; raise it with the radius. Try 32–128. |

Save and reload; see [reloading edits](../../README.md#reloading-edits). The [configuration reference](../../README.md#configuration-reference) covers the TOML settings.

## Differences from the original

The easing inside the shader and the example timing match the original. The default blur radius is larger (80 instead of 50). The blur is a new Gaussian-weighted 64-sample spiral instead of Burn-My-Windows' shared helper, which uses 15 directions with 3 steps each by default. The radius is in logical pixels, the upstream settings are GLSL constants, and output uses premultiplied alpha.

## Compatibility and cost

Rendered with Umbriel 1.1.0 in a headless session at scale 1, at several points of opening and closing. Fractional scaling, rotation, HDR and performance were not tested.

Up to 64 texture samples per pixel in a single pass, only while a transition runs. Lower `BLUR_SAMPLES` if large windows stutter. The blur cannot spread beyond the animated window rectangle, so the outer edge stays bounded.

## Attribution

Original shader: Justin Garza, [Burn-My-Windows `focus.frag`](https://github.com/Schneegans/Burn-My-Windows/blob/main/resources/shaders/focus.frag). License: [GPL-3.0-or-later](../../LICENSES/BurnMyWindows-GPL-3.0-or-later.txt). This port is distributed under the same license.
