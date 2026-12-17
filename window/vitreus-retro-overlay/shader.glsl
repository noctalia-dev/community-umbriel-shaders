// Vitreus Retro window overlay: the cassette's details inside the window's
// bottom corners - eight straight vertical grip slots with a lit right edge at
// the bottom right, and a slotted screw at the bottom left (the Cassette
// drawer details in bar_glass.plm). Painted over the sampled window pixels;
// everything else passes through untouched. Static. GLSL ES 1.00.

const vec3 INK = vec3(0.169, 0.157, 0.200);    // #2b2833 deep/ink
const vec3 SLOT = vec3(0.219, 0.208, 0.248);   // mix(#2b2833, white, 6%) grip fill
const vec3 SCREW = vec3(0.485, 0.478, 0.504);  // mix(#2b2833, white, 38%) screw fill
const vec3 WHITE = vec3(1.0);

const float SLOT_W = 6.0;    // grip slot width
const float SLOT_H = 18.0;   // grip slot height: 18 px up from the bottom edge
const float SLOT_GAP = 10.5; // grip slot spacing
const float SLOT_IN = 17.0;  // inset from the right edge (slots reach y = H)
const float SCREW_R = 3.6;   // screw radius
const float SCREW_IN = 12.0; // screw inset from the left and the bottom edge

// Signed distance to an axis-aligned rounded rectangle centred on the origin.
float rrect_sd(vec2 p, vec2 half, float r) {
    vec2 q = abs(p) - half + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

// Palette-aware colouring (after community/window/liquid-glass): keep the
// original shade and whiteness, tint with the palette; without a palette the
// hardcoded Retro colours come back untouched.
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
    vec3 slotCol = theme_color(SLOT, 0.25);
    vec3 inkCol = theme_color(INK, 0.25);
    vec4 outc = s;

    // Eight grip slots at the bottom right, reaching the bottom edge, each
    // with a thin lit right edge.
    float yc = H - SLOT_H * 0.5;
    for (int k = 0; k < 8; k++) {
        float xc = W - SLOT_IN - float(k) * SLOT_GAP;
        float cov = 1.0 - smoothstep(-aa, aa,
            rrect_sd(p - vec2(xc, yc), vec2(SLOT_W * 0.5, SLOT_H * 0.5), 0.0));
        outc = over(outc, vec4(slotCol * cov, cov));
        float lit = 1.0 - smoothstep(-aa, aa,
            rrect_sd(p - vec2(xc + 3.6, yc), vec2(0.6, SLOT_H * 0.5), 0.0));
        lit *= 0.45;
        outc = over(outc, vec4(WHITE * lit, lit));
    }

    // Slotted screw at the bottom left: fill, ink ring, diagonal slot line.
    vec2 c = vec2(SCREW_IN, H - SCREW_IN);
    float sd = length(p - c) - SCREW_R;
    float cov = 1.0 - smoothstep(-aa, aa, sd);
    outc = over(outc, vec4(theme_color(SCREW, 0.25) * cov, cov));
    float ring = (1.0 - smoothstep(-aa, aa, sd - 0.55))
               - (1.0 - smoothstep(-aa, aa, sd + 0.55));
    ring = clamp(ring, 0.0, 1.0);
    outc = over(outc, vec4(inkCol * ring, ring));
    vec2 a = c + vec2(-2.0, 2.0);
    vec2 b = c + vec2(2.0, -2.0);
    vec2 v = b - a;
    float t = clamp(dot(p - a, v) / max(dot(v, v), 0.001), 0.0, 1.0);
    float line = 1.0 - smoothstep(-aa, aa, length(p - a - t * v) - 0.65);
    outc = over(outc, vec4(inkCol * line, line));
    return outc;
}
