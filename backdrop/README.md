# Glass backdrops

Use a translucent app to see the scene through the glass. Umbriel draws the
backdrop first, so opaque text, controls and images stay sharp. Each preset
works on its own and can share the pane with a translucent Umbriel title bar.

You need an Umbriel build with [glass inputs](https://github.com/noctalia-dev/umbriel/pull/1232)
and [multipass effects](https://github.com/noctalia-dev/umbriel/pull/1233)
(`8bcb9198` or a later main build). Check `umbriel --version`.

## Try one

Start with Gentle Liquid Glass. Save [effect.toml](gentle-liquid-glass/effect.toml),
[01-blur-x.glsl](gentle-liquid-glass/01-blur-x.glsl) and
[02-lens.glsl](gentle-liquid-glass/02-lens.glsl) together in
`~/.config/umbriel/shaders/community/backdrop/gentle-liquid-glass/`.
Keep the [MIT notice](../LICENSES/Barrulus-MIT.txt) with the files.

Append the path to your existing include list and add a window rule.
Replace `^foot$` with your app's ID pattern. Run `umbriel windows --json`
to find the ID.

```toml
[include]
files = ["shaders/community/backdrop/gentle-liquid-glass/effect.toml"]

[[window_rule]]
match.app_id = "^foot$"
backdrop_effect = "glass.gentle-liquid"
blur_ignore_alpha = 0.01
```

Run `umbriel config validate` and reload with `umbriel msg config-reload`.
To switch, include the new preset and change `backdrop_effect` in the same rule.
Use `"off"` to restore the usual blur settings. The last matching rule that
sets the key wins. Backdrops have no global selector or pool. You can still
use an independent [window effect](../window/) over the content.

If the glass is missing, check that the app background is translucent and
its alpha exceeds `blur_ignore_alpha`. Choose a threshold below the background
alpha and above zero to leave fully transparent margins clear. Built-in blur
can stay disabled. To show backdrops in screenshots, set `in_capture = true`
under `[effects]`.

## Choose a pane

The previews show the same synthetic sunset behind a translucent window.
All twelve use two full-resolution passes per visible pane. The frosted and
patterned variants also use Umbriel's blur input. Try limiting the effect to
one app or setting `[effects] max_fps` if the animation costs too much.

| Preview | Preset | Appearance |
| --- | --- | --- |
| <img src="gentle-liquid-glass/preview.png" width="180" alt="Gentle Liquid Glass preview"> | [Gentle Liquid Glass](gentle-liquid-glass/) · `glass.gentle-liquid` | A shallow bevel and four slowly drifting bulges give the background a soft wobble. |
| <img src="clear-liquid-glass/preview.png" width="180" alt="Clear Liquid Glass preview"> | [Clear Liquid Glass](clear-liquid-glass/) · `glass.clear-liquid` | A strong bevel folds the scenery inward, with moving bulges and a hint of colour separation. |
| <img src="frosted-liquid-glass/preview.png" width="180" alt="Frosted Liquid Glass preview"> | [Frosted Liquid Glass](frosted-liquid-glass/) · `glass.frosted-liquid` | Soft focus spreads across the pane while the edges bend and the scenery drifts. |
| <img src="dark-frosted-liquid-glass/preview.png" width="180" alt="Dark Frosted Liquid Glass preview"> | [Dark Frosted Liquid Glass](dark-frosted-liquid-glass/) · `glass.dark-frosted-liquid` | Smoked glass darkens the moving frost for extra contrast behind light text. |
| <img src="pink-cloud-glass/preview.png" width="180" alt="Pink Cloud Glass preview"> | [Pink Cloud Glass](pink-cloud-glass/) · `glass.pink-cloud` | Curling pink and violet clouds bend the background and soften it where they gather. |
| <img src="grey-smoke-glass/preview.png" width="180" alt="Grey Smoke Glass preview"> | [Grey Smoke Glass](grey-smoke-glass/) · `glass.grey-smoke` | Rolling grey smoke softens the scene and bends straight lines as it rises. |
| <img src="rainbow-smoke-glass/preview.png" width="180" alt="Rainbow Smoke Glass preview"> | [Rainbow Smoke Glass](rainbow-smoke-glass/) · `glass.rainbow-smoke` | Drifting clouds cycle through a spectrum of colours as their density changes. |
| <img src="flame-tendril-glass/preview.png" width="180" alt="Flame Tendril Glass preview"> | [Flame Tendril Glass](flame-tendril-glass/) · `glass.flame-tendril` | Amber and red flames flicker along the bottom edge and refract the scene as they climb. |
| <img src="rainfall-glass/preview.png" width="180" alt="Rainfall Glass preview"> | [Rainfall Glass](rainfall-glass/) · `glass.rainfall` | Sliding droplets leave clear trails through cool condensation. |
| <img src="ripple-drops-glass/preview.png" width="180" alt="Ripple Drops Glass preview"> | [Ripple Drops Glass](ripple-drops-glass/) · `glass.ripple-drops` | Seven overlapping ripple patterns bend the scene into broad rings with pale blue crests. |
| <img src="rorschach-glass/preview.png" width="180" alt="Rorschach Glass preview"> | [Rorschach Glass](rorschach-glass/) · `glass.rorschach` | Mirrored pools of dark glass split and rejoin, bending the background along their rims. |
| <img src="speaker-ripple-glass/preview.png" width="180" alt="Speaker Ripple Glass preview"> | [Speaker Ripple Glass](speaker-ripple-glass/) · `glass.speaker-ripple` | Mirrored waves bend and colour the scene in response to the 64-band audio spectrum. |
