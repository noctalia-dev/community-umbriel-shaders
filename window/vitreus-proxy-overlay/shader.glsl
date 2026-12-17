// Vitreus Proxy window overlay: the shell's hazard-stripe rail inside the
// window bottom (bar_glass.plm: a #0b0d10 band with slanted #ffd21f stripes on
// a 16 px period and dot columns at both ends). Painted over the window pixels;
// everything else passes the sampled frame through untouched. Static.
// GLSL ES 1.00.

const vec3 YELLOW = vec3(1.0, 0.824, 0.122);  // #ffd21f hazard stripes and dots
const vec3 BLACK = vec3(0.043, 0.051, 0.063); // #0b0d10 band and dark dots

const float BAND_H = 10.0;  // rail height
const float GAP = 3.0;      // gap between rail and window bottom
const float PERIOD = 16.0;  // stripe period
const float STRIPE_W = 8.0; // stripe width at the top
const float SLANT = 5.0;    // leftward lean over the band height

// Palette-aware colouring (after community/window/liquid-glass): keep the
// original shade and whiteness, tint with the palette; without a palette the
// hardcoded Proxy colours come back untouched.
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

vec4 window(vec2 uv) {
    vec4 s = umbriel_sample(uv); // premultiplied window pixels underneath
    vec2 p = uv * umbriel_size;  // logical px from the window's top-left
    float W = umbriel_size.x;
    float H = umbriel_size.y;
    float aa = 1.0 / max(umbriel_scale, 0.01);
    float inset = min(54.0, W * 0.15);
    float y0 = H - GAP - BAND_H;

    // Band rectangle, inset from the sides like the shell's rail.
    float bx = p.x - inset;
    float by = p.y - y0;
    float rect = smoothstep(-aa, aa, bx) * (1.0 - smoothstep(-aa, aa, bx - (W - 2.0 * inset)))
               * smoothstep(-aa, aa, by) * (1.0 - smoothstep(-aa, aa, by - BAND_H));

    vec4 outc = s;
    outc = over(outc, vec4(theme_color(BLACK, 0.25) * rect, rect));

    // Slanted yellow stripes: the pattern shears left going down the band.
    float f = mod(bx - SLANT * (1.0 - by / BAND_H), PERIOD);
    float stripe = rect * smoothstep(-aa, aa, f)
                 * (1.0 - smoothstep(STRIPE_W - aa, STRIPE_W + aa, f));
    outc = over(outc, vec4(theme_color(YELLOW, 0.0) * stripe, stripe));

    // Dot columns at both ends: 7 columns x 4 rows, radius and colour stepping
    // per column, staggered by column parity, kept inside the inset ends.
    for (int cc = 0; cc < 7; cc++) {
        float x = 8.0 + float(cc) * (inset - 16.0) / 6.0;
        float r = 0.5 + float(cc) * 0.28;
        vec3 col = mod(float(cc), 2.0) == 0.0 ? theme_color(YELLOW, 0.0)
                                              : theme_color(BLACK, 0.25);
        for (int cw = 0; cw < 4; cw++) {
            float y = H - 14.5 + float(cw) * 3.2 + mod(float(cc), 2.0) * 1.6;
            float cov = 1.0 - smoothstep(-aa, aa,
                min(length(p - vec2(x, y)), length(p - vec2(W - x, y))) - r);
            outc = over(outc, vec4(col * cov, cov));
        }
    }
    return outc;
}
