# Senbonzakura Kurohana Step Reveal

A full-scene workspace transition inspired by Byakuya Kuchiki's Senbonzakura Kageyoshi from *BLEACH*. Eight staggered diagonal cuts reveal the incoming workspace through a darkened scene, accompanied by Sakura edge lighting and a flowing Pearl Sheen petal storm.

This is an unofficial, fan-made effect and is not affiliated with or endorsed by the *BLEACH* rights holders.

![Senbonzakura Kurohana Step Reveal preview](preview.png)

Preview rendered in a headless Umbriel session using synthetic workspace content. It shows an intermediate frame, not the complete animation.

## Use

Save [effect.toml](effect.toml) and [shader.glsl](shader.glsl) together in `~/.config/umbriel/shaders/community/animation/senbonzakura-workspace/`, keeping the [MIT license](../../LICENSES/MoonLazza-MIT.txt).

Merge [config.toml](config.toml) into your Umbriel configuration:

```toml
[include]
files = ["shaders/community/animation/senbonzakura-workspace/effect.toml"]

[animation]
enabled = true

[animation.workspaces]
enabled = true
style = "reveal"
effect = "senbonzakura-workspace"
duration_ms = 2200
curve = "easeout"
```

Append the include path to an existing `files` array and merge the animation settings into existing tables. The `reveal` style is required for this full-scene workspace transition.

## Compatibility and cost

Requires Umbriel's workspace reveal API, including `umbriel_sample_incoming`, and the workspace `style = "reveal"` setting.

Tested with **Umbriel 0.1.0 (`846492cd3612`)** on an AMD Radeon RX 6750 XT using Mesa RadeonSI and OpenGL ES 3.2.

The repository preview tool successfully rendered the shader in a headless compositor. The installed Umbriel build lacks test clock controls, so preview timing is approximate. No GPU performance benchmark is claimed.

## Attribution

Author/contributor: MoonLazza. License: [MIT](../../LICENSES/MoonLazza-MIT.txt). Unofficial work inspired by Byakuya Kuchiki's Senbonzakura Kageyoshi in BLEACH.
