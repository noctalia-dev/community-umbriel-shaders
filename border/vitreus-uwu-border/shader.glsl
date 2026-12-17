// Vitreus UwU border: cat ears on the top corners, a grape ring around the
// outside of the perimeter, three twinkling stars along the top edge, whiskers
// fanning out of the bottom corners, and a hard pink offset shadow that
// diffuses at its outer edge. Geometry follows Vitreus/pages/bar_glass.plm's
// UwU stickers, in logical pixels measured from the client hole; the hole
// itself is never painted. Static, no animation.

const vec3 GRAPE = vec3(0.153, 0.102, 0.369);   // #271a5e
const vec3 PINK = vec3(1.0, 0.561, 0.784);      // #ff8fc8
const vec3 SHADOW = vec3(1.0, 0.239, 0.604);    // #ff3d9a
const vec3 WHITE = vec3(1.0);
const vec3 LILAC_A = vec3(0.914, 0.886, 1.0);   // #e9e2ff at the ear base
const vec3 LILAC_B = vec3(0.831, 0.784, 1.0);   // #d4c8ff at the ear tip

const float EAR_HALF = 23.0;   // half of the 46 px ear base
const float EAR_H = 34.0;      // ear height above the top edge
const float EAR_LEAN = 10.0;   // how far the tip slopes outward
const float EAR_OUTLINE = 3.0; // grape outline width inside the ear edge
const float RING_W = 5.0;      // grape ring width around the perimeter
const float SHADOW_OFF = 4.5;  // pink shadow offset, right and down
const float SHADOW_FADE = 5.0; // soft diffusion at the shadow's outer edge
const float STAR_GAP = 44.0;   // star spacing along the top edge
const float STAR_OUTLINE = 1.0; // grape rim half-width (3 px stroke on Vitreus
                                // eats the thin sparkle arms at these radii)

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

// Distance to a segment, for the whisker capsules.
float seg_sd(vec2 p, vec2 a, vec2 b) {
    vec2 v = b - a;
    float t = clamp(dot(p - a, v) / max(dot(v, v), 0.001), 0.0, 1.0);
    return length(p - a - t * v);
}

// Signed distance to the rounded client rectangle, after the prelude.
float round_sd(vec2 pc, vec2 half, vec4 radius) {
    float r = pc.y < 0.0 ? (pc.x < 0.0 ? radius.x : radius.y)
                         : (pc.x < 0.0 ? radius.w : radius.z);
    r = min(r, min(half.x, half.y));
    vec2 q = abs(pc) - half + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

// One cat ear perched on the top edge, base centered at x = cx; dir slopes the
// tip outward (-1 leans left, +1 leans right). Premultiplied RGBA result.
vec4 ear(vec2 p, float cx, float dir, float aa) {
    vec2 a = vec2(cx - EAR_HALF, 4.0); // base dips into the hole for a clean join
    vec2 b = vec2(cx + EAR_HALF, 4.0);
    vec2 c = vec2(cx + dir * EAR_LEAN, -EAR_H);
    float sd = tri_sd(p, a, b, c);
    float cover = 1.0 - smoothstep(-aa, aa, sd);
    if (cover <= 0.0) {
        return vec4(0.0);
    }
    float outline = smoothstep(-EAR_OUTLINE - aa, -EAR_OUTLINE + aa, sd);
    vec2 g = (a + b + c) / 3.0; // inner triangle shrinks toward the centroid
    float inner = tri_sd(p, g + (a - g) * 0.52, g + (b - g) * 0.52, g + (c - g) * 0.52);
    float pink = 1.0 - smoothstep(-aa, aa, inner);
    float body = clamp(1.0 - outline - pink, 0.0, 1.0);
    vec3 lilac = mix(theme_color(LILAC_A, 0.0), theme_color(LILAC_B, 0.0),
                     clamp(-p.y / EAR_H, 0.0, 1.0));
    return vec4(lilac * body + theme_color(PINK, 0.0) * pink
                + GRAPE * outline, cover);
}

// A whisker: 4 px grape line with a 1.8 px white core, from 6 px inside the
// edge to 26 px outside, tips fanning by `fan`.
vec4 whisker(vec2 p, float edge, float dir, float y, float fan, float aa) {
    vec2 a = vec2(edge - dir * 6.0, y);
    vec2 b = vec2(edge + dir * 26.0, y + fan);
    float d = seg_sd(p, a, b);
    float cov = 1.0 - smoothstep(2.0 - aa, 2.0 + aa, d);
    float core = 1.0 - smoothstep(0.9 - aa, 0.9 + aa, d);
    return vec4(mix(GRAPE, WHITE, core) * cov, cov);
}

// A four-point twinkling star: tips at r, diagonal corners at 0.3 r, 3 px grape
// stroke over the fill. Exact distance to the two quadrant edges plus a folded
// inside test, so the fill metric stays honest in the middle of the star.
float star_sd(vec2 q, float r) {
    float k = 0.3 * r;
    float d = min(seg_sd(q, vec2(0.0, r), vec2(k, k)),
                  seg_sd(q, vec2(k, k), vec2(r, 0.0)));
    bool inside = q.y < k ? q.x < r - q.y * 7.0 / 3.0
                          : (q.y < r ? q.x < (r - q.y) * 3.0 / 7.0 : false);
    return inside ? -d : d;
}

vec4 star(vec2 p, vec2 c, float r, vec3 col, float aa) {
    float sd = star_sd(abs(p - c), r);
    float outer = 1.0 - smoothstep(-aa, aa, sd - STAR_OUTLINE);
    float fill = 1.0 - smoothstep(-aa, aa, sd + STAR_OUTLINE);
    return vec4(mix(GRAPE, col, fill) * outer, outer);
}

// Source-over for premultiplied RGBA: src over dst.
vec4 over(vec4 dst, vec4 src) {
    return src + dst * (1.0 - src.a);
}

vec4 border(vec2 uv) {
    float d = umbriel_border_distance(uv);
    if (d < 0.0) {
        return vec4(0.0); // never paint inside the client hole
    }
    vec2 size = umbriel_border_hole.zw * umbriel_size;
    vec2 p = (uv - umbriel_border_hole.xy) * umbriel_size;
    float aa = 1.0 / max(umbriel_scale, 0.01);
    vec2 half = size * 0.5;

    // Hard pink shadow: the rounded silhouette offset right/down, solid at the
    // window and diffusing over SHADOW_FADE px at its outer edge, on the
    // bottom and right sides only, behind everything else.
    float d_off = round_sd(p - half - vec2(SHADOW_OFF), half, umbriel_border_radius);
    float side = clamp(step(size.y, p.y) * step(0.0, p.x)
                     + step(size.x, p.x) * step(0.0, p.y), 0.0, 1.0);
    float shA = side * (1.0 - smoothstep(0.0, SHADOW_FADE, d_off));
    vec4 outc = vec4(theme_color(SHADOW, 0.0) * shA, shA);

    // Grape ring hugging the outside of the perimeter; the distance field
    // already follows umbriel_border_radius, so the corners come out rounded.
    float ring = 1.0 - smoothstep(RING_W - aa, RING_W + aa, d);
    outc = over(outc, vec4(GRAPE * ring, ring));

    // Whiskers fanning out of the bottom corners, then the stars along the
    // top: stickers sit on top of the ring.
    for (int i = 0; i < 3; i++) {
        float fi = float(i) - 1.0;
        outc = over(outc, whisker(p, 0.0, -1.0, size.y - 20.0 + fi * 7.0, fi * 6.0, aa));
        outc = over(outc, whisker(p, size.x, 1.0, size.y - 20.0 + fi * 7.0, fi * 6.0, aa));
    }
    for (int s = 0; s < 3; s++) {
        float fs = float(s) - 1.0;
        // Twinkle out of phase around each star's own centre; ~2 s period.
        float r = (s == 1 ? 7.0 : 5.0)
            * (1.0 + 0.22 * sin(umbriel_time * 3.0 + float(s) * 2.1));
        vec3 col = s == 0 ? theme_color(vec3(1.0, 0.886, 0.478), 0.5)    // #ffe27a
                 : (s == 1 ? theme_color(WHITE, 0.0)
                           : theme_color(vec3(0.498, 0.827, 1.0), 0.75)); // #7fd3ff
        outc = over(outc, star(p, vec2(size.x * 0.5 + fs * STAR_GAP, -9.0), r, col, aa));
    }

    // Ears last, so they sit on top of the ring instead of being cut by it.
    float cx = min(40.0, max(25.0, size.x * 0.5 - 24.0));
    outc = over(outc, ear(p, cx, -1.0, aa));
    outc = over(outc, ear(p, size.x - cx, 1.0, aa));
    return outc;
}
