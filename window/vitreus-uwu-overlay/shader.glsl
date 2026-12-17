// Vitreus UwU window overlay: two hearts bobbing in the bottom-left corner and
// a trail of three paw prints in the bottom-right corner, painted over the
// window content with grape outlines, as in Vitreus/pages/bar_glass.plm.
// Everything else passes the sampled window pixels through untouched.
// Static, no animation. GLSL ES 1.00.

const vec3 GRAPE = vec3(0.153, 0.102, 0.369);  // #271a5e
const vec3 PINK = vec3(1.0, 0.561, 0.784);     // #ff8fc8 paw fill
const vec3 ROSE = vec3(1.0, 0.431, 0.706);     // #ff6eb4 first heart
const vec3 LILAC = vec3(0.714, 0.612, 1.0);    // #b69cff second heart
const vec3 WHITE = vec3(1.0);

// Palette-aware colouring (after community/window/liquid-glass): keep the
// original shade and whiteness, tint with the palette; without a palette the
// hardcoded UwU colours come back untouched.
vec3 theme_color(vec3 original, float position) {
    if (umbriel_palette_count <= 0) return original;
    float value = max(original.r, max(original.g, original.b));
    float white = min(original.r, min(original.g, original.b)) / max(value, 0.0001);
    return value * mix(umbriel_palette_at(position).rgb, vec3(1.0), white * 0.75);
}

// Exact signed distance to a triangle, negative inside (after iq).
float tri_sd(vec2 p, vec2 a, vec2 b, vec2 c) {
    vec2 e0 = b - a, e1 = c - b, e2 = a - c;
    vec2 v0 = p - a, v1 = p - b, v2 = p - c;
    vec2 q0 = v0 - e0 * clamp(dot(v0, e0) / dot(e0, e0), 0.0, 1.0);
    vec2 q1 = v1 - e1 * clamp(dot(v1, e1) / dot(e1, e1), 0.0, 1.0);
    vec2 q2 = v2 - e2 * clamp(dot(v2, e2) / dot(e2, e2), 0.0, 1.0);
    float s = sign(e0.x * e2.y - e0.y * e2.x);
    vec2 d = min(min(vec2(dot(q0, q0), s * (v0.x * e0.y - v0.y * e0.x)),
                     vec2(dot(q1, q1), s * (v1.x * e1.y - v1.y * e1.x))),
                 vec2(dot(q2, q2), s * (v2.x * e2.y - v2.y * e2.x)));
    return -sqrt(d.x) * sign(d.y);
}

// Heart: two lobes plus a downward triangle, unioned (after bar_glass). x
// returns the exact union distance, y the same shape dilated by 1.5 px for the
// grape rim; the union of min-ed SDFs goes shallow where the parts overlap, so
// the rim is layered as its own shape instead of thresholded from this one.
vec2 heart_sd(vec2 q, float r) {
    float dl = length(q - vec2(-0.52 * r, -0.3 * r)) - 0.62 * r;
    float dr = length(q - vec2(0.52 * r, -0.3 * r)) - 0.62 * r;
    float dt = tri_sd(q, vec2(-1.12 * r, -0.1 * r), vec2(0.0, 1.2 * r),
                      vec2(1.12 * r, -0.1 * r));
    return vec2(min(min(dl, dr), dt),
                min(min(dl + 1.5, dr + 1.5), dt - 1.5));
}

// Paw print: main pad plus four toes, unioned (after bar_glass).
float paw_sd(vec2 q) {
    float d = length(q - vec2(0.0, 2.4)) - 6.0;
    d = min(d, length(q - vec2(-6.4, -3.2)) - 3.4);
    d = min(d, length(q - vec2(-2.4, -7.6)) - 3.4);
    d = min(d, length(q - vec2(2.4, -7.6)) - 3.4);
    d = min(d, length(q - vec2(6.4, -3.2)) - 3.4);
    return d;
}

// Source-over for premultiplied RGBA: src over dst.
vec4 over(vec4 dst, vec4 src) {
    return src + dst * (1.0 - src.a);
}

vec4 window(vec2 uv) {
    vec4 s = umbriel_sample(uv); // premultiplied window pixels underneath
    vec2 p = uv * umbriel_size;  // logical px from the window's top-left
    float aa = 1.0 / max(umbriel_scale, 0.01);
    vec4 outc = s;

    // Two hearts in the bottom-left corner: grape rim, coloured fill, white
    // glint; pulsing and bobbing out of phase, like the Vitreus shell.
    for (int hh = 0; hh < 2; hh++) {
        float phase = umbriel_time * 3.6 + float(hh) * 1.7;
        float r = (hh == 0 ? 5.5 : 4.5) * (1.0 + 0.13 * sin(phase));
        vec2 h = vec2(22.0 + float(hh) * 22.0,
                      umbriel_size.y - 11.0 + 1.5 * sin(phase));
        vec2 hs = heart_sd(p - h, r);
        float rim = 1.0 - smoothstep(-aa, aa, hs.y);
        float fill = 1.0 - smoothstep(-aa, aa, hs.x);
        float glint = 1.0 - smoothstep(-aa, aa,
            length((p - h) - vec2(-0.7 * r, -0.5 * r)) - 0.2 * r);
        vec4 src = vec4(GRAPE * rim, rim);
        src = over(src, vec4(mix(theme_color(hh == 0 ? ROSE : LILAC, 0.0),
                                 WHITE, glint * 0.8) * fill, fill));
        outc = over(outc, src);
    }

    // Three paw prints in the bottom-right corner, alternating y offset.
    for (int pw = 0; pw < 3; pw++) {
        vec2 c = vec2(umbriel_size.x - 26.0 - float(pw) * 28.0,
                      umbriel_size.y - 12.0 + (mod(float(pw), 2.0) == 0.0 ? 0.0 : -3.0));
        float ps = paw_sd(p - c);
        float cover = 1.0 - smoothstep(-aa, aa, ps);
        float fill = 1.0 - smoothstep(-aa, aa, ps + 1.3);
        outc = over(outc, vec4(mix(GRAPE, theme_color(PINK, 0.0),
                                   fill) * cover, cover));
    }
    return outc;
}
