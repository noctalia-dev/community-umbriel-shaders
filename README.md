# Community Umbriel Shaders

A collection of reusable GLSL effects for the [Umbriel Wayland compositor](https://github.com/noctalia-dev/umbriel), organised by kind.

This collection includes Shubh Swastik by Zero (`zero_likes_nothing`), community presets by Barrulus, Dual Orbit by neonvoidx, the four kzzzt presets by weegs710, [Oscilloscope](border/oscilloscope/) by cows on Discord, bundled Umbriel examples, and the original minimal animation example. Browse the categories for descriptions, previews, and copyable settings:

| Kind | What it affects |
| --- | --- |
| [Animation](animation/) | Window lifecycle and movement; workspace, overview, scratchpad, focus and layer transitions |
| [Backdrop](backdrop/) | Glass, frost and moving patterns behind translucent windows |
| [Border](border/) | The focused window’s decoration, with optional inner overlays and light |
| [Window](window/) | Window content, including companion border overlays |
| [Screen](screen/) | A whole output |
| [Cursor](cursor/) | The area around the pointer |

Ten new [paired window transitions](animation/) include Shattered Glass, Wet Paint,
Flame Grilled, Glitch, Cells, Void, Old TV, VHS, Magic, and Triangle Flaps.

**Umbriel After Dark** groups coordinated cursor, border, window, screen,
opening and closing effects, the Witching Hour workspace transition and
[Spooky Move](animation/spooky-move/), a slower, stretchier movement animation.
**Psychedelic** groups a fractal workspace iris,
a rolling border with its inward overlay, a subtle window veil, a short
[Fractal Trail](cursor/fractal-trail/) cursor and
opening/closing animations. Choose either family in the plugin to select its
members and **Apply family**. Membership and defaults are declared in
[families.toml](families.toml); each shader keeps its own files and settings.

**Flowering Vine** pairs its border and inward overlay with
[Blossom Trail](cursor/blossom-trail/), [Dappled Light](window/dappled-light/),
the rolling [Vine Plait](animation/vine-plait/) workspace transition, and
[Petal Gather](animation/petal-gather/)/[Petal Scatter](animation/petal-scatter/)
opening and closing animations. It has no screen or movement default.

[**Witching Hour**](animation/witching-hour/) adds a Halloween workspace reveal:
a ragged orange-and-green fire portal unveils the next workspace in place.
It requires the newer workspace `style = "reveal"` API.

[**Shake Locator**](cursor/shake-locator/) reveals rings when you shake the mouse.
[**Shake Grow**](cursor/shake-grow/) builds a growing arrow beneath the pointer
with continued shaking. Both disappear when movement settles and use cursor
motion history without a continuously running animation clock.

For adjustments, see the [configuration reference](#configuration-reference),
[border width and overlays](#border-width-padding-and-overlays), and the
**Configuration options** section in each effect's README.

Thirteen recovered [full-scene workspace transitions](animation/) include
[Iris](animation/workspace-iris/), [Burn](animation/workspace-burn/), Shatter,
Tile Gravity, Venetian Blinds, Sand Collapse, CRT Scanline, Melt, Dust Cloud,
Glitch Phase, Noctalia Wave, Transporter and Wipe. They animate complete scenes,
including wallpaper and shell surfaces, using Umbriel’s current reveal API.
Each includes a standalone preset, activation example and animated preview.

[**Vampire Blood Wash**](animation/vampire-blood-wash/) reveals the full workspace
through a glossy diagonal crimson wash, with distinct upward and downward sweeps.
Pair it with [**Vampire Wake**](cursor/vampire-wake/), a crimson cursor trail with
blood-red sparks and fluttering bats.

## Compatibility

The twelve [Glass backdrops](backdrop/#choose-a-pane) need the glass and
multipass APIs in Umbriel main from [`8bcb9198`](https://github.com/noctalia-dev/umbriel/commit/8bcb9198460d33d676959b17755a4c0356aa8db7).
Use a translucent app and [select a backdrop in a window rule](backdrop/#try-one).

[**Speaker Ripple**](window/speaker-ripple/) adds an audio visualiser inside
the window: pressure rings kick inward and recoil with the spectrum, with
individual frequency bands bending different sections. It uses the same
64-band audio feed as the presets below.

[Spectrum](border/spectrum/), [Music Radiance](cursor/music-radiance/) and
[Music Smoke](window/music-smoke/) port bumbriel's audio halo, rainbow cursor
and rising window smoke to the current 64-band spectrum API,
tested with Umbriel `76477c2`. They need Noctalia's audio provider or the
[standalone Python analyser](tools/README.md#standalone-audio-analyser).

Use Umbriel with the preset effects API introduced in [commit `512e2fb3`](https://github.com/noctalia-dev/umbriel/commit/512e2fb3). The `0.1.0` version number alone does not distinguish older builds; check the commit printed by `umbriel --version` when available.

[Comet](cursor/comet/), [Fairy Tail](cursor/fairy-tail/), [Pond Wake](cursor/pond-wake/), and [Starlight](cursor/starlight/) additionally require the newer cursor pointer-history API (`umbriel_pointer_count` and `umbriel_pointer_path[64]`). They were shader-tested against local Umbriel cursor revision `a8cdaca1`; the original preset-effects API alone cannot run them. [Train Tracks](cursor/train-tracks/) also uses this API and was tested with revision `2145668`.

Check configuration and source loading with `umbriel config validate`.
Compile and inspect each selected shader in Umbriel; a configuration check alone
does not compile GLSL. Each shader's README records its costs and limitations.

## Install

### Download individual effects

Choose an effect from the category pages and download its **`effect.toml` and every GLSL file it names**. Single-pass effects usually use `shader.glsl`. Glass presets use two numbered files. On GitHub, open each file and use **Download raw file** to save its contents. Keep the linked license notice with your downloaded files.

For example, download [Glow’s preset](cursor/glow/effect.toml) and [shader](cursor/glow/shader.glsl) into:

```text
~/.config/umbriel/shaders/community/cursor/glow/
  effect.toml
  shader.glsl
```

You only need the effects you choose. Their `config.toml` files, READMEs, and previews are references; Umbriel loads the preset and shader files.

Some border effects also need a companion window overlay. Their READMEs link the additional files and show where to save them. Keep the same relative layout; for example, Flowering Vine needs these four files:

```text
~/.config/umbriel/shaders/community/
  border/flowering-vine/
    effect.toml
    shader.glsl
  window/flowering-vine-overlay/
    effect.toml
    shader.glsl
```

The border preset includes its companion automatically. You do not need to select or include the overlay separately.

### Enable your chosen effect

Each effect directory contains one or more GLSL files, `effect.toml` (the preset definition), `config.toml` (a copyable activation example), and a README. **Include `effect.toml`, then select its preset name.** For example, merge this into `~/.config/umbriel/config.toml`:

```toml
[include]
files = [
  "shaders/community/cursor/glow/effect.toml",
]

[effects]
cursor = "glow"
```

If those tables already exist, append the include paths to `files` and add the selectors inside the existing `[effects]` table. Do not paste duplicate TOML tables. `config.toml` files are examples to merge, not files to include. A trailing comma in the `files` array is valid TOML.

The paths above assume the standard config location. Relative include paths resolve from the TOML file containing them; shader paths resolve from the TOML file defining the preset. Any readable directory works, including `~/.config`; `/usr/share` is not required. Keep `effect.toml` with its GLSL files, and retain any companion directory listed in its README.

Save the configuration to reload, then run:

```sh
umbriel validate
```

Including a preset makes it available but does not enable it. Do not define the same preset name twice, for example by including both a bundled preset and its community copy. Border presets include their companion overlay automatically; do not include that overlay separately.

To update an individually downloaded effect, download its files again, including any companion files. Keep your own customised copies separately if you want to preserve your edits.

### Optional: download the whole collection

If you want to browse and try the whole collection locally, you can download the repository ZIP or clone it. For a new installation:

```sh
mkdir -p ~/.config/umbriel/shaders
git clone https://github.com/noctalia-dev/community-umbriel-shaders.git \
  ~/.config/umbriel/shaders/community
```

For the ZIP, extract its contents into `~/.config/umbriel/shaders/community`. Both options use the same include paths as the individual downloads above. If you choose a different location, adjust your include paths accordingly.

To update a Git clone later:

```sh
git -C ~/.config/umbriel/shaders/community pull --ff-only
```

Keep your own edited copies outside that checkout if you want to update without merging shader edits.

## Selecting and disabling effects

The four persistent selectors live under `[effects]`: `border`, `window`, `screen`, and `cursor`. The preset name is shown in each effect’s README; some names contain a literal dot, such as `"window.crt"`.

```toml
[effects]
window = "window.crt" # after including window/crt/effect.toml
cursor = ""           # disable the default cursor effect
```

Animation effects use an event selector instead:

```toml
[include]
files = ["shaders/community/animation/wobbly-lifecycle/effect.toml"]

[animation]
enabled = true

[animation.windows_in]
enabled = true
effect = "wobbly-lifecycle"
duration_ms = 620
curve = "linear"
```

Use `effect = ""` to remove a custom animation selection. Set the event’s `enabled = false` to disable that transition entirely. Each animation README provides suitable events and timing.

Use `backdrop_effect` in a window rule for [glass behind the client](backdrop/).
Backdrops take a single preset name or `"off"`. They have no global selector.
A window effect can still process the content above the glass.

Window rules can select or disable border/window effects, and outputs can override the screen effect:

```toml
[[window_rule]]
match.app_id = "^foot$"
border_effect = "paper"          # include border/paper/effect.toml
window_effect = "paper-content" # include window/paper-content/effect.toml

[[window_rule]]
match.app_id = "^mpv$"
window_effect = "off"

[output."HDMI-A-1"]
screen_effect = "off"
```

Replace application and output names with your own. Animation selections are global per event, and cursor effects have no per-window override.

## Configuration reference

This reference covers the effect configuration supported by **upstream Umbriel
`main` at [`2040758e`](https://github.com/noctalia-dev/umbriel/commit/2040758e5a33bed1fe5f56e830951346e13ed02f)**,
checked on 2026-10-01 against its [effects documentation](https://github.com/noctalia-dev/umbriel/blob/2040758e5a33bed1fe5f56e830951346e13ed02f/docs/user/effects.md),
[configuration parser](https://github.com/noctalia-dev/umbriel/blob/2040758e5a33bed1fe5f56e830951346e13ed02f/src/config/fields_effects.cpp),
and [animation documentation](https://github.com/noctalia-dev/umbriel/blob/2040758e5a33bed1fe5f56e830951346e13ed02f/docs/user/animation.md).
The backdrop and multipass additions below follow [Umbriel’s merged material API](https://github.com/noctalia-dev/umbriel/blob/8bcb9198460d33d676959b17755a4c0356aa8db7/docs/user/effects.md#material-passes).
Pools and runtime selection need a build that includes those features; the
collection's original minimum revision predates them.

There are three places to edit:

| File | What to change |
| --- | --- |
| Your Umbriel `config.toml` | Includes, effect selection, animation timing, decoration size, and theme colours. |
| An effect's `effect.toml` | Its preset definition: drawing area, border speed, companion overlay, light, or cursor radius. |
| An effect's GLSL files | Visual details such as thickness, opacity, particle size, and colours. Each effect's README lists its controls and shipped values. |

The `config.toml` beside each shader is an activation example, not an additional
file loaded by its preset. Edit your installed files. Preserve a personal copy
before updating the collection.

### Global effects settings

These keys go under `[effects]` in your main configuration. Defaults below are
Umbriel defaults, which individual activation examples may override.

| Key | Default / accepted values | Effect of changing it |
| --- | --- | --- |
| `border` | `""`; border preset or pool name | Selects the focused window's decoration effect. Empty string clears the default. |
| `window` | `""`; window preset or pool name | Selects an effect for window content, including unfocused and fullscreen windows. Empty string clears the default. |
| `screen` | `""`; screen preset or pool name | Selects a whole-output effect. Empty string clears the default. |
| `cursor` | `""`; cursor preset or pool name | Selects the effect around the pointer. Empty string clears the default. |
| `max_fps` | Integer `0`–`240`, default `0` | Caps frames requested by animated effects. Lower values reduce effect-driven rendering and smoothness, not animation speed. `0` follows output refresh. |
| `in_capture` | `false` / `true`, default `false` | `true` includes backdrop, window, screen and cursor effects in screencopy and image-copy captures. Border effects are always included. |

`[[window_rule]]` accepts `border_effect`, `window_effect` and `backdrop_effect`.
An output table accepts `screen_effect`. Choose a preset or use `"off"` to
disable that slot. Border, window and screen selectors also accept pools. The last matching window rule that sets a key wins. These settings
are independent of a border's companion `overlay`. See the
[selection examples](#selecting-and-disabling-effects).

### Preset settings

Edit the existing `[effects.preset."name"]` table in `effect.toml`. Do not
redeclare an included preset in your main configuration: duplicate preset
definitions are errors. Names share a namespace with pools, must be nonempty,
and cannot be `off` or contain `/`. Quote names containing a literal dot.

| Key | Applies to | Umbriel default / range | Effect of changing it |
| --- | --- | --- | --- |
| `kind` | All | Required: `animation`, `backdrop`, `border`, `window`, `screen`, `cursor` | Determines where the shader runs and its required entry point. Changing the name alone does not convert a shader to another kind. |
| `shader` | All | No default; file path | Loads the GLSL file relative to the defining TOML file. Missing/unreadable source leaves the preset inert. Maximum source size is 256 KiB. |
| `passes` | Backdrop, window | 1–8 ordered `{ shader = "file.glsl" }` tables | Replaces `shader`. Each file has the same entry point and 256 KiB limit. |
| `backdrop_input` | Backdrop | Optional subtable | Sets native blur radius, blur passes, sampling padding and whether a translucent title bar shares the pane. See [Glass](backdrop/). |
| `glass` | Backdrop | Optional subtable | Controls refraction, bezel, dispersion, highlight, outline and tint for shaders that read `umbriel_glass`. |
| `palette` | All | `false` | Supplies theme colours. It changes appearance only if the shader reads the palette; otherwise it has no visual effect. |
| `padding` | Border | Integer `0`–`1024`, default `0`, logical pixels | Reserves space outside the native ring. More room permits outward decoration; it does not automatically enlarge the artwork. Too little clips it. Keep a shader's `ring_padding` equal to this value. |
| `speed` | Border | `0`–`10`, default `1.0` | Multiplies the border and attached overlay's time: `0.5` is half speed, `2` is double speed. `0` fixes time at zero. |
| `animated` | Border | `true` | `false` fixes the border and attached overlay's time at zero; it does not remove them. |
| `overlay` | Border | `""` | Names a separately defined **window preset** that paints inside the focused window with the border's clock and visibility gate. Remove the key or use `""` to omit the inward pass. Pools and `"off"` are not overlay selections. |
| `radius` | Cursor | Integer `0`–`4096`, default `0`, logical pixels | Half-size of the square being shaded. `0` means the whole output. A smaller square may clip artwork; whether it also resizes the artwork depends on that shader's coordinates. |

Only border presets accept `padding`, `speed`, `animated`, `overlay`, and
`light`; only cursor presets accept `radius`. Screen and animation
presets have just `kind`, `shader`, and `palette`. There is no generic TOML
`opacity`, `strength`, `width`, custom-uniform, or parameter table in this API.

### Border light

A `[effects.preset."name".light]` table enables compositor light from the
painted ring. These values belong in that subtable, not the parent preset.

| Key | Default / range | Effect of changing it |
| --- | --- | --- |
| `spread` | Integer `1`–`256`, default `80`, logical pixels | Larger values spread light farther from the ring. |
| `intensity` | `0`–`4`, default `1.0` | Larger values brighten the light; `0` makes it invisible. |
| `threshold` | `0`–`1`, default `0.5` | Higher values restrict emission to brighter ring pixels; lower values let more of the ring emit. |

Remove the **whole light table, including its fields**, to disable the light
pass. An empty light table still enables it with defaults. This is separate
from any glow painted by the shader itself. Light adds rendering/blur work,
and its brightness can vary with output scale.

### Animation settings

`[animation]` provides the master `enabled` switch (default `true`) and default
`duration_ms` (`250`) and `curve` (`"easeout"`). Event-specific values override
the default timeline; some events ship with their own defaults. Use each
shader's activation example as the starting point.

| Key in `[animation.<event>]` | What it does |
| --- | --- |
| `effect` | Selects an animation preset. `""` removes the custom selection; pools are not accepted. |
| `enabled` | `false` disables this transition. The master switch must also be enabled. |
| `duration_ms` | Integer `1`–`10000`; larger values make a non-spring transition last longer. Spring curves determine their own duration. |
| `curve` | Easing name, cubic Bézier string, or `"spring:<damping>,<stiffness>"`. Shaders using linear progress keep their internal phase timing regardless of easing, but a spring still changes event duration. |

The events accepting these keys are `windows_in`, `windows_out`,
`windows_move`, `workspaces`, `overview`, `scratchpad`, `border`,
`dim_unfocused`, and `layers`. A shader still needs to suit the event: a
closing fade is generally unsuitable for movement. `windows_drag` accepts
only `physics = true/false`, not a custom effect.

Built-in curves include `linear`, `ease`, `easeout`, `snappy`, `bounce`, and
`elastic`. A Bézier string such as `"0.05,0.9,0.1,1.0"` uses x coordinates
between 0 and 1. Register reusable curves in `[animation.beziers]` as four-number
arrays or `[animation.springs]` as `{ damping = 1.0, stiffness = 900 }`.
Spring damping below 1 overshoots; higher stiffness settles faster.

Other event settings affect native presentation: opening/closing `style` and
`scale` are ignored while a working custom lifecycle shader is selected;
overview `workspace_curve` controls filmstrip movement; scratchpad `dim`,
`blur`, `scale`, `maximize`, and `fullscreen` control its presentation; and
`dim_unfocused.dim` controls unfocused opacity. See upstream's
[animation reference](https://github.com/noctalia-dev/umbriel/blob/2040758e5a33bed1fe5f56e830951346e13ed02f/docs/user/animation.md)
for these native behaviours.

### Preset pools and runtime selection

On upstream builds supporting pools, define `[effects.pool."name"]`:

| Key | Values | Effect |
| --- | --- | --- |
| `kind` | Required: `border`, `window`, `screen`, or `cursor` | All members must have this kind. |
| `choose` | Required array of preset names | Lists available members in order. Include their definitions separately. Pools cannot contain pools. |
| `selection` | `"unused_first"` (default), `"round_robin"`, `"random"` | Chooses the least-held member (ties in list order), the next member in sequence, or a uniformly random member. |

Select the pool wherever a persistent preset can be selected. Each owner
keeps its selection; this does not cycle colours or effects every frame.
Animation events and border overlays accept individual presets only.

Runtime commands use a colon between the action and its argument:

```sh
umbriel msg effect-border-set:rainbow
umbriel msg effect-border-toggle
umbriel msg effect-border-reset
umbriel effects --json
```

Replace `border` with `window`, `screen`, or `cursor` for the other slots.
`set:<name>` selects a preset/pool, `set:off` suppresses the slot,
`cycle:<pool>` advances through a pool, `toggle` toggles suppression, and
`reset` returns to configuration. Window/border commands default to the focused
window; screen commands default to the preferred output. Runtime overrides
take precedence over configuration and are not saved to disk. See upstream's
[runtime selection reference](https://github.com/noctalia-dev/umbriel/blob/2040758e5a33bed1fe5f56e830951346e13ed02f/docs/user/effects.md#runtime-selection)
for explicit targets.

## Customising a shader

In `.glsl`, `#define NAME value` and `const float NAME = value;` are active
code. GLSL comments use `//` or `/* ... */`. In `.toml`, `#` starts a comment.
The per-effect tuning tables describe GLSL edits, not new TOML keys. Where
the shader has no named control, the table identifies the expression to edit.
Sizes may be logical pixels, buffer pixels, or fractions of a window: use the
units given for that shader. Mathematical constants and coordinate adapters
are implementation details, not visual controls.

### Border width, padding, and overlays

These controls do different jobs:

| Desired change | Control |
| --- | --- |
| Remove artwork covering the inside of the window | Disable the border's `overlay`. |
| Thin the painted effect while keeping the window decoration | Change the shader's width/extent controls, in both halves of a paired effect. |
| Change the actual window decoration | Change `[appearance] border_width`; update any hardcoded overlay geometry to match. |
| Give outward artwork more drawing room | Change preset `padding` and the matching GLSL `ring_padding` together. |
| Reduce light spilling outside the border | Adjust/remove the `.light` table, or adjust a shader's own glow. |

For example, to make an **outer-only Rainbow** variant, copy
`border/rainbow/` to `border/rainbow-thin/`, keep its shader, and replace the
copy's `effect.toml` with:

```toml
[effects.preset."rainbow-thin"]
kind = "border"
shader = "shader.glsl"
padding = 14
speed = 1
animated = true
```

Include `shaders/community/border/rainbow-thin/effect.toml` and select
`[effects] border = "rainbow-thin"`. Both the companion `[include]` block and
the `overlay` key are absent. This leaves the outer rainbow without inward
paint. Keep `padding = 14`, matching `ring_padding` in the copied shader.
Do not disable overlays by misspelling their name or breaking an include.

For an existing paired preset, removing `overlay` (or setting it to `""`)
is enough to stop its inward pass. Remove its companion include too if it is
no longer needed; preserve other includes. A separately selected
`[effects] window = "rainbow-overlay"` or window rule still runs independently
and must be cleared separately.

For a variant that keeps its overlay, retain the relative companion paths.
If you copy and customise the companion too, give it a new preset name, update
the border's `overlay` and include path, and edit matching visual controls in
both shaders. Copying a folder alone does not rename its preset. Do not load
two definitions of the same name.

Several overlays hardcode `ring_width = 6.0` and a client radius of `4.0`,
matching `[appearance] border_width = 6` and `corner_radius = 10`. For a
3-pixel border with the same outer radius, their client radius becomes
`max(10 - 3, 0) = 7`. Update both the radius macro and the literal used in the
distance function where present. Other overlays use different geometry; follow
their own README. These appearance sizes accept integers from 0 to 100 logical
pixels. Per-window decoration overrides must also match these assumptions. The [Rainbow instructions](border/rainbow/#configuration-options)
cover all three ways to narrow that effect.

### Reloading edits

Umbriel watches referenced shader files and configuration. Save your edits;
`umbriel msg config-reload` explicitly reloads the running session. An animation
already in progress keeps its existing shader, so trigger a new event to check
changes. Run `umbriel config validate` for configuration/source-loading errors and
inspect compositor logs for GLSL compilation errors. Configuration validation
does not compile shaders. A failed shader can render plainly, so an error is
not a reliable way to select a thinner effect.

The tuning tables describe the shipped source. They do not imply that every
custom value has been visually tested. Check the shader again after changing it,
including its behaviour at window/output edges and over transparent content.

## Theme colours

Most presets that draw coloured artwork enable `palette = true` and read
`accent_primary`, `accent_secondary`, `warning`, and `error` from `[colors]`.
`glow`, `accent-pulse`, and `tv-glitch` use the primary accent; cycling rainbow
effects interpolate through the four colours. Other artwork uses palette stops
with its original dark shading and pale highlights. Sampled window content is
only tinted where the effect already applies a colour treatment.

[Music Radiance](cursor/music-radiance/) retains its original rainbow cycle
and does not read the palette.

```toml
[colors]
accent_primary = "#CBA6F7"
accent_secondary = "#89B4FA"
warning = "#F9E2AF"
error = "#F38BA8"
```

A theme or wallpaper-colour generator can write these settings to an included TOML file. Umbriel reloads config changes; it does not extract a palette from the wallpaper itself. Values in your main config override included values.

Set `palette = false` in an installed preset's `effect.toml` to restore its
original colours (shown in the static previews). For paired borders and window
overlays, set it in both presets; the setting is independent for each half.

Fifteen effects remain palette-neutral because they transform existing content
without a separate coloured artwork layer: animation `example`, `reveal`,
`squash`, `vhs`, `wobbly-lifecycle`, `wobbly-move`, `spooky-move`, and
`workspace-transation-vhs-ripple`; cursor `spotlight`; screen `vignette`; and
window `adaptive-text-v4`, `crt`, `dappled-light`, `flap-board`, and `scanlines`. Their distortion,
channel separation, contrast, or darkening continues to use the source image.

[Pond Wake](cursor/pond-wake/) also ignores the theme palette: its stirred
bioluminescence deliberately stays blue-green, controlled by `BIO_COLOUR`.
[Starlight](cursor/starlight/) uses neutral white sparkles with untinted refraction.

## Troubleshooting

- **`unknown key effects`:** the file was read, but an older Umbriel build does not understand the preset API. Update/rebuild, then log out and back in. Moving the file cannot fix an unrecognised setting.
- **`include not found` or unreadable shader:** check the path, and download `effect.toml` and all its GLSL files. Border dependencies must retain their relative directory layout.
- **Unknown preset or wrong kind:** check the selector against the effect’s README and make sure its definition is included.
- **Duplicate preset:** remove the extra definition/include; do not load a bundled preset and its community copy under the same name.
- **No visible change:** selecting the name is required. Borders need a focused, decorated, non-fullscreen, non-urgent window. Animation effects appear only during their event.
- **GLSL compile failure:** inspect Umbriel’s logs for the preset name and driver message. `umbriel validate` checks configuration, not GPU compilation.
- **Effects missing from capture:** window, screen, and cursor effects are excluded from screencopy/image-copy captures by default. Set `[effects] in_capture = true` to include them; this can increase capture cost. Border effects already appear.

## Catalogue metadata and families

The local catalogue covers 151 licensed presets and ten families. Each effect's
`metadata.toml` supplies its display name, description, contributor, licence
notices, tags and supported uses. `families.toml` groups related
members; each member can still be applied independently. Families have no folders,
copied assets or separate activation configs. Existing presets and
shader files remain the source of installation dependencies.

Only entries with `publish = true` in `metadata.toml` appear in generated
catalogues. Families opt in separately with the same field in each `[families.<id>]` definition.
Omitting it means `false`. Tags describe the shader; they do not publish it.
The existing 151 entries and ten families are explicitly opted in. Experimental
folders can remain in the repository without appearing in the catalogue.
Published effects must have published dependencies, and published families must
contain only published members.

`animation/example` is excluded from automatic catalogue installation until its
original licensing is clarified. The audio variants of Accent Pulse and Pulse
remain manual alternatives described in their READMEs.

Validate the complete catalogue with:

```sh
python3 tools/catalogue.py --draft --output /tmp/community-shader-catalogue.json
python3 -m unittest discover -s tools -p test_catalogue.py
```

This generates a working-tree draft, not a published API snapshot. See the
[catalogue contract](docs/shader-catalogue-contract.md) for publication and
metadata requirements. Community shaders target latest Umbriel; incompatible
shaders are updated or withdrawn.

To validate and preview unpublished metadata too, use
`--draft --include-unpublished`. This produces a non-installable development
snapshot; production generation rejects that option. The plugin's explicitly
configured local-checkout mode includes experiments for contributor testing.

## Contributing

For assistant-guided shader creation, use [SKILL.md](SKILL.md). It provides
LLM-agnostic instructions for Umbriel's shader API, preset packaging, and validation.

Use one top-level directory per kind and a lowercase kebab-case directory per effect:

```text
animation/<name>/
backdrop/<name>/
border/<name>/
window/<name>/
screen/<name>/
cursor/<name>/
```

Include `metadata.toml`, all GLSL passes, `effect.toml`, a copyable `config.toml`, and a README with a preview, compatibility, tuning, cost, attribution, and license. A preset definition should not enable itself. Document any companion effects and use relative paths. Do not include personal keybinds, app assignments, machine paths, or binaries.

Submit new shaders and families with `publish = false`. Maintainers review and
test them before approving `publish = true`. Unpublished files in this public
repository are still public; the flag controls catalogue inclusion, not access.
See [publication and review](docs/catalogue-publication.md) for the CI checks and
required GitHub review settings. The metadata flag alone is not a permission check.

Generate the preview for your new preset using your installed Umbriel:

```sh
python3 tools/render-preview.py cursor/your-effect
```

This writes that preset's `preview.png` using an isolated headless compositor
and synthetic sample content. It requires Python 3.11+, Umbriel, grim and an
accessible graphics render device. Inspect the PNG and include it in your PR.
See [preview-tool instructions](tools/README.md) for setup, animation options
and limitations. The tool renders one preset per invocation.

Shaders use GLSL ES 1.00 and the entry point for their kind: `vec4 animation(vec2 uv)`, `backdrop`, `border`, `window`, `screen`, or `cursor`. Do not supply `#version`, `main`, or precision declarations. Return premultiplied RGBA. See the [Umbriel effect API](https://github.com/noctalia-dev/umbriel/blob/main/docs/user/effects.md) for uniforms and sampling semantics.

Check config paths and GLSL compilation, then test the effect in a compositor, including both ends of animation events. Mark any untested behaviour honestly. Keep loops bounded and document previous-frame feedback and other expensive operations.

## Attribution and licensing

Barrulus’s contributed presets are [MIT licensed](LICENSES/Barrulus-MIT.txt). The six bundled Umbriel examples retain [Noctalia’s MIT notice](LICENSES/Noctalia-MIT.txt). Each effect README identifies its source. Keep the appropriate notice when redistributing those shaders.

Dual Orbit is [MIT licensed by neonvoidx](LICENSES/neonvoidx-MIT.txt).

The four kzzzt presets and the three singularity presets are [MIT licensed by weegs710](LICENSES/weegs710-MIT.txt).

Crimson Thread is [MIT licensed by SKAND9337](LICENSES/SKAND9337-MIT.txt).

Sky Manipulation is [MIT licensed by AngieAlter](LICENSES/AngieAlter-MIT.txt).

Pointer Smear is [MIT licensed by SKAND9337](LICENSES/SKAND9337-MIT.txt).

`animation/tv-glitch` is ported from Simon Schneegans’s [Burn-My-Windows](https://github.com/Schneegans/Burn-My-Windows) and is [GPL-3.0-or-later](LICENSES/BurnMyWindows-GPL-3.0-or-later.txt), like its source.

`animation/focus` is ported from Justin Garza’s Focus effect in Burn-My-Windows and is also [GPL-3.0-or-later](LICENSES/BurnMyWindows-GPL-3.0-or-later.txt).

Sandevistan is [MIT licensed by SKAND9337](LICENSES/SKAND9337-MIT.txt).

The pre-existing `animation/example` shader is by Lemmy; its original contribution did not declare a license, and this contribution does not relicense it.

[Oscilloscope](border/oscilloscope/) is by cows on Discord (GitHub: acous).
Its source gist declares no licence; catalogue inclusion does not assign one
on the author’s behalf.

### Colour-blindness texture cues

The [screen collection](screen/README.md#colour-blindness-texture-cues) includes
protan, deutan and tritan shimmer presets plus four deutan pattern variants.
These experimental presets encode colour differences as animated texture across the output.

[Film Grain](screen/film-grain/) adds subtle animated grain across the output,
retaining the older library preset originally intended as a visual-snow reading aid.

## Christmas family

The Christmas family offers [Fairy Lights](border/fairy-lights/),
[Gold Tinsel](border/tinsel-gold/), [Silver Tinsel](border/tinsel-silver/),
[Unicorn Parade](border/unicorn-parade/), [Snowflake Trail](cursor/snowflake-trail/),
[Santa Cursor](cursor/santa-cursor/), [Candy Cane](border/candy-cane/),
[Santa Corners](border/santa-corners/) and [Christmas Snow](screen/christmas-snow/).
Tinsel, Unicorn Parade, Candy Cane and Santa Corners include automatic inward companions.
Family defaults select Gold Tinsel, Snowflake Trail
and Christmas Snow; the independent window and animation slots remain available.
