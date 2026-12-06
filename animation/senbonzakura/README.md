# Senbonzakura Pearl Sheen

A procedural window animation inspired by Byakuya Kuchiki's Senbonzakura Kageyoshi from *BLEACH*. A flowing storm of luminous Sakura petals reveals window contents when opening and disperses in the opposite direction when closing.

![Senbonzakura Pearl Sheen preview](preview.png)

Preview rendered in a headless Umbriel session using synthetic window content. It shows an intermediate opening frame, not the complete animation.

## Use

Save [effect.toml](effect.toml) and [shader.glsl](shader.glsl) together in:

```text
~/.config/umbriel/shaders/community/animation/senbonzakura/
```

Merge [config.toml](config.toml) into your Umbriel configuration:

```toml
[include]
files = [
    "shaders/community/animation/senbonzakura/effect.toml",
]

[animation]
enabled = true

[animation.windows_in]
enabled = true
effect = "senbonzakura"
duration_ms = 740
curve = "easeout"

[animation.windows_out]
enabled = true
effect = "senbonzakura"
duration_ms = 740
curve = "ease"
```

Append the include path to an existing `files` array and merge the animation settings into existing tables. Do not create duplicate TOML tables.

## Compatibility and cost

Requires Umbriel animation preset support and GLSL ES 1.00 fragment-shader support.

The particle search uses a fixed, bounded neighbourhood of 63 candidates per fragment. Rendering cost depends on window dimensions, resolution, and GPU performance.

Preview rendered with **Umbriel 0.1.0 (`846492cd3612`)** on an AMD Radeon RX 6750 XT using Mesa RadeonSI and OpenGL ES 3.2.

The installed Umbriel build lacks test clock controls, so preview timing is approximate. No GPU performance benchmark is claimed.

## Attribution

Author/contributor: MoonLazza. License: [MIT](../../LICENSES/MoonLazza-MIT.txt). Unofficial work inspired by Byakuya Kuchiki's Senbonzakura Kageyoshi in *BLEACH*.
