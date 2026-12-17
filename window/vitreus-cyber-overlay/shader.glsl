// Vitreus Cyber window overlay: the theme's digital rain over the window -
// columns of tiny mirrored glyph clusters falling at different speeds with a
// brighter head and a fading tail (matrix.wgsl, compacted: 3x5 dot glyphs on a
// 12x16 cell instead of 5x7 on 17x24), kept at low alpha so the app content
// stays legible, plus very faint scanlines. Animated: follows the border clock.
// GLSL ES 1.00.

const vec3 MINT = vec3(0.0, 0.898, 1.0);    // #00e5ff trail fallback
const vec3 MINTHI = vec3(0.490, 0.953, 1.0); // #7df3ff head fallback

const float CW = 12.0;  // rain column width
const float CH = 16.0;  // rain row height

// Palette-aware colouring (after community/window/liquid-glass): keep the
// original shade and whiteness, tint with the palette; without a palette the
// hardcoded Cyber colours come back untouched.
vec3 theme_color(vec3 original, float position) {
    if (umbriel_palette_count <= 0) return original;
    float value = max(original.r, max(original.g, original.b));
    float white = min(original.r, min(original.g, original.b)) / max(value, 0.0001);
    return value * mix(umbriel_palette_at(position).rgb, vec3(1.0), white * 0.75);
}

// Source-over for premultiplied RGBA: src over dst.
vec4 over(vec4 dst, vec4 src) {
    return src + dst * (1.0 - src.a);
}

// Cheap deterministic hash in [0,1) (after matrix.wgsl).
float hash(vec2 q0) {
    vec2 q = fract(q0 * vec2(0.1031, 0.1030));
    q += dot(q, q.yx + vec2(33.33));
    return fract((q.x + q.y) * q.x);
}

vec4 window(vec2 uv) {
    vec4 s = umbriel_sample(uv); // premultiplied window pixels underneath
    vec2 p = uv * umbriel_size;  // logical px from the window's top-left
    float W = umbriel_size.x;
    float H = umbriel_size.y;
    float aa = 1.0 / max(umbriel_scale, 0.01);
    float t = umbriel_time;
    vec3 acc = umbriel_palette_count > 0 ? umbriel_palette_at(0.0).rgb : MINT;
    vec3 thi = theme_color(MINTHI, 0.0);

    // Faint scanlines: one dark line every 3 px, up to 5% darker.
    float lines = 0.5 + 0.5 * cos(p.y * 2.0943951);
    s.rgb *= 1.0 - 0.05 * lines;

    vec4 outc = s;

    // Digital rain, worked out per pixel from the column and row (no memory):
    // each column decides whether it rains, how fast, how long its trail and
    // where it started; the head is bright, the trail fades behind it.
    float col = floor(p.x / CW);
    float row = floor(p.y / CH);
    float rows = ceil(H / CH);
    float live = hash(vec2(col, 1.7));
    if (live >= 0.35) {
        float speed = 2.5 + 4.5 * hash(vec2(col, 4.1));   // rows a second
        float trail = 6.0 + 10.0 * hash(vec2(col, 9.3));
        float span = rows + trail + 6.0;
        float head = mod(t * speed + span * hash(vec2(col, 2.9)), span);
        float behind = head - row;
        if (behind >= 0.0 && behind <= trail) {
            // The glyph in this cell: a 3x5 dot grid, mirrored left to right so
            // it reads as a symbol; which symbol changes over time.
            float which = floor(t * (3.0 + 9.0 * step(behind, 1.0))
                          + hash(vec2(col, row)) * 40.0);
            vec2 local = fract(vec2(p.x / CW, p.y / CH));
            float gx = floor((local.x - 0.25) * 6.0);
            float gy = floor((local.y - 0.15) * 7.143);
            float inl = step(0.0, gx) * step(gx, 2.0)
                      * step(0.0, gy) * step(gy, 4.0);
            float fx = min(gx, 2.0 - gx);
            float on = inl
                     * step(0.5, hash(vec2(fx + col * 7.0 + which * 3.0,
                                           gy + row * 11.0)));
            float fade = pow(1.0 - behind / trail, 1.6);
            float tip = 1.0 - smoothstep(0.0, 1.2, behind);
            vec3 rgb = mix(acc, thi, tip);
            float a = on * mix(fade * 0.10, 0.18, tip);
            outc = over(outc, vec4(rgb * a, a));
        }
    }
    return outc;
}