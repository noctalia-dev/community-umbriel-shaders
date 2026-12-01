# Candy Cane Overlay

The inward portion of [Candy Cane](../../border/candy-cane/), automatically selected by its border.

![Candy Cane Overlay in a private compositor over synthetic content](preview.png)

The preview shows the inward portion alone; see the linked border for the combined effect.

## Use

Save this directory's `effect.toml` and `shader.glsl` beneath
`~/.config/umbriel/shaders/community/window/candy-cane-overlay/`, retaining the license below.
Merge [config.toml](config.toml) into your configuration, appending to existing
include lists and merging existing tables:

```toml
[include]
files = ["shaders/community/border/candy-cane/effect.toml"]

[effects]
border = "christmas.candy-cane"
```

## Tuning and cost

Keep `border/candy-cane/` and `window/candy-cane-overlay/` together: the border
includes and selects its inward companion automatically. Do not separately select
the companion as the general window effect. Both halves share client-relative
geometry and preserve source alpha inside the window. Artwork is restricted to
the edge; the overlay returns the centre unchanged beyond 72 logical pixels.

Edit controls in **both** shaders. `FACE_SCALE` sets character size
(default 0.68); `STRIPE_WIDTH = 12` controls stripe spacing.
Border padding is 40 logical pixels. Enlarging characters may require more
padding and a larger overlay edge band. Fixed loops draw six faces with local
bounds rejection. No feedback, extra textures or border-light pass. Animated
border/overlay clocks request frames while active; the overlay follows border
focus. Faces intentionally cover a small amount of content near the edge.

## Compatibility and validation

Targets current Umbriel's preset API. Preview captures use an isolated headless
compositor and synthetic content. All selected shaders and companions compiled on Umbriel 0.1.0 (`68b669a`).
Desktop appearance and motion were approved on 2026-12-01. HDR, output rotation, fractional scaling and hardware performance
have not been verified.

## Attribution

Original procedural artwork by Barrulus.
[MIT license](../../LICENSES/Barrulus-MIT.txt).
