# Santa Cursor

A tiny Santa sleigh and two reindeer follow a short snowy pointer path.

![Santa Cursor in a private compositor over synthetic content](preview.png)

## Use

Save this directory's `effect.toml` and `shader.glsl` beneath
`~/.config/umbriel/shaders/community/cursor/santa-cursor/`, retaining the license below.
Merge [config.toml](config.toml) into your configuration, appending to existing
include lists and merging existing tables:

```toml
[include]
files = ["shaders/community/cursor/santa-cursor/effect.toml"]

[effects]
cursor = "christmas.santa-cursor"
```

## Tuning and cost

Uses the 64-point `umbriel_pointer_path` API with time-weighted curves adapted
from Witchfire / Vampire Wake. `FOLLOW_DELAY = 0.60` places the sleigh near the
mouse's position 600 ms ago, with a minimum 96-pixel path distance when available.
Two reindeer are spaced 28 pixels ahead along the same curve. Short startup paths
scale the whole team down together instead of omitting the sleigh. No straight
extension or velocity projection is used. Figures turn with the curve's tangent.

`MAX_TRAIL = 240` caps visible snow length; `TRAIL_LIFE = 1.50` limits its age.
The team fades between 0.85 and 1.45 seconds after motion stops. `SNOW_WIDTH = 3.4`
is the snow half-width. `radius = 36` pads the retained path for artwork.

The compositor retains **two seconds of history** for this API. Fast sweeps can
therefore damage a much larger rectangle than the visible 240-pixel cap. This
tradeoff supplies the longer, smoother motion of Witchfire. There are no feedback
buffers or continuous clock reads. Two bounded passes each process up to 63
segments with six curve subdivisions, stopping at the visible length/age limit.
Tight reversals can overlap characters; very short paths produce a smaller team.

## Compatibility and validation

Targets current Umbriel's preset API. Preview captures use an isolated headless
compositor and synthetic content. The shader compiles and renders on Umbriel 0.1.0 (`68b669a`). HDR, output rotation, fractional scaling and hardware performance
have not been verified.

## Attribution

Original procedural artwork by Barrulus. Curve interpolation adapted from
Witchfire / Vampire Wake, derived from Comet and Noctalia’s trail shader.
[Barrulus MIT](../../LICENSES/Barrulus-MIT.txt) and
[Noctalia MIT](../../LICENSES/Noctalia-MIT.txt).
