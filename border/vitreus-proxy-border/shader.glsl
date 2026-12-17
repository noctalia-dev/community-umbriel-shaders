// Vitreus Proxy border: the Proxy body's look as an outer slab frame around the
// window - a slanted near-black plate with a thin pale outline and a hard offset
// edge in the second accent, like the shell's drawers (bar_glass.plm body rule:
// border 1.4u pale, shadow 2.5u/3u at 85% in deep). The frame leans like the
// shell's plates: top edge shifted right, bottom edge left, by sk over the height.
// Everything is drawn outside the client hole only. Static, no animation.

// Frame fill: the palette's window-background slot (0.25), so the slab reads as
// part of the screen under any palette; with no palette the Proxy background
// #10161d is the fallback.
const vec3 PALE = vec3(0.572, 0.601, 0.622);   // mix(#e8f1f5, #10161d, 0.4): outline
                                               // fallback when no palette is active
const vec3 DEEP = vec3(0.165, 0.549, 1.0);     // #2a8cff hard offset edge

const float MT = 1.75;  // slab margin above the hole
const float MB = 1.75;  // slab margin below the hole
const float SR = 4.0;   // outer rounded corner radius
const float EDGE = 1.75; // hard edge offset, right and down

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

// Signed distance to the slanted rounded slab around the hole. p is in logical
// px from the hole's top-left; the y-dependent shift un-skews the parallelogram
// so a plain rounded-rect SDF does the work.
float slab_sd(vec2 p, vec2 size, float sk) {
    float mh = sk * 0.5 + 1.75; // keeps all four hole corners inside the frame
    float tot = size.y + MT + MB;
    float shift = sk * (0.5 - (p.y + MT) / tot);
    vec2 c = vec2(p.x - shift - size.x * 0.5, p.y - size.y * 0.5);
    vec2 half = vec2(size.x * 0.5 + mh, tot * 0.5);
    float r = min(SR, min(half.x, half.y));
    vec2 q = abs(c) - half + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

vec4 border(vec2 uv) {
    float d = umbriel_border_distance(uv);
    if (d < 0.0) {
        return vec4(0.0); // never paint inside the client hole
    }
    vec2 size = umbriel_border_hole.zw * umbriel_size;
    vec2 p = (uv - umbriel_border_hole.xy) * umbriel_size;
    float aa = 1.0 / max(umbriel_scale, 0.01);
    float sk = clamp(size.y * 0.03, 4.0, 10.0);
    float sd = slab_sd(p, size, sk);
    vec3 bg = umbriel_palette_count > 0 ? umbriel_palette_at(0.25).rgb
                                        : vec3(16.0, 22.0, 29.0) / 255.0;

    // Hard offset edge in the first accent at 85%, behind the plate.
    float sh = (1.0 - smoothstep(-aa, aa, slab_sd(p - vec2(EDGE, EDGE), size, sk))) * 0.85;
    vec4 outc = vec4(theme_color(DEEP, 0.0) * sh, sh);

    // Background fill across the slab, outside the hole.
    float plate = 1.0 - smoothstep(-aa, aa, sd);
    outc = over(outc, vec4(bg * plate, plate));

    // Outline after the fill: a ~3 px stroke centred on the outer slab edge
    // (1.5 px outside it, 1.5 px over the fill). Raw palette accent_primary
    // (slot 0.0), no tinting; PALE is the no-palette fallback.
    float band = (1.0 - smoothstep(-aa, aa, sd - 1.5))
               - (1.0 - smoothstep(-aa, aa, sd + 1.5));
    band = clamp(band, 0.0, 1.0);
    vec3 outline_col = umbriel_palette_count > 0 ? umbriel_palette_at(0.0).rgb : PALE;
    outc = over(outc, vec4(outline_col * band, band));
    return outc;
}
