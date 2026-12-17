// Vitreus Cyber border: a neon HUD frame around the window - a compact
// near-black slab in the window-background colour, a ~1 px neon hairline on its
// outer edge, four L-shaped corner brackets with a soft glow just outside the
// corners, a ruler of ticks under the bottom edge and a tiny terminal readout
// with a blinking block cursor at the bottom right (the Cyber HUD marks in
// bar_glass.plm and the CyHud component in vitreus.plm). Nothing is painted
// inside the client hole. Animated: the readout cycles and the cursor blinks.

const vec3 FILL_FB = vec3(4.0, 7.0, 13.0) / 255.0;   // #04070d frame fill fallback
const vec3 MINT = vec3(0.0, 0.898, 1.0);             // #00e5ff hairline fallback
const vec3 MINTHI = vec3(0.490, 0.953, 1.0);         // #7df3ff bracket core, readout
const vec3 CYBER_PINK = vec3(1.0, 43.0 / 255.0, 214.0 / 255.0); // Cyber deep #ff2bd6 halo

const float MT = 3.5;        // slab margin: hole edges + 3.5 land the hairline
                             // on pixel centres for full coverage
const float SR = 3.0;        // slab corner radius (Cyber corner_rounding 3)
const float OUTLINE = 0.5;   // hairline half-width: ~1 px visible with AA
const float BR_OFF = 6.5;    // bracket corner point, outward from the hole
                             // corner (+0.5 lands the stroke on pixel centres)
const float BR_ARM = 15.0;   // bracket arm length along each edge
const float BR_GLOW = 2.5;   // glow half-width (stroke 5 px)
const float BR_CORE = 0.85;  // core half-width (stroke 1.7 px)
const float TICK_START = 22.5; // first tick, from the left hole corner
const float TICK_GAP = 6.0;    // tick spacing
const float TICK_Y = 8.5;      // ticks start this far below the hole edge
const float TW = 0.55;         // tick half-width (1.1 px line)
const float GLOW_REACH = 14.0;   // exterior halo falloff, px from the slab edge
const float GLOW_STRENGTH = 0.6; // halo alpha at the slab edge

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

// Signed distance to an axis-aligned rounded rectangle centred on the origin.
float rrect_sd(vec2 p, vec2 half, float r) {
    vec2 q = abs(p) - half + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

// Distance from p to the segment a-b (bracket arms).
float seg_sd(vec2 p, vec2 a, vec2 b) {
    vec2 v = b - a;
    float t = clamp(dot(p - a, v) / max(dot(v, v), 0.001), 0.0, 1.0);
    return length(p - a - t * v);
}

// Cheap deterministic hash in [0,1) for the readout glyph pattern.
float hash(vec2 q0) {
    vec2 q = fract(q0 * vec2(0.1031, 0.1030));
    q += dot(q, q.yx + vec2(33.33));
    return fract((q.x + q.y) * q.x);
}

vec4 border(vec2 uv) {
    float d = umbriel_border_distance(uv);
    if (d < 0.0) {
        return vec4(0.0); // never paint inside the client hole
    }
    vec2 size = umbriel_border_hole.zw * umbriel_size;
    vec2 p = (uv - umbriel_border_hole.xy) * umbriel_size;
    float W = size.x;
    float H = size.y;
    float aa = 1.0 / max(umbriel_scale, 0.01);
    vec3 acc = umbriel_palette_count > 0 ? umbriel_palette_at(0.0).rgb : MINT;
    vec3 bg = umbriel_palette_count > 0 ? umbriel_palette_at(0.25).rgb : FILL_FB;
    vec3 thi = theme_color(MINTHI, 0.0);

    // Compact frame fill: the window-background slot, rounded like the window.
    float sd = rrect_sd(p - vec2(W * 0.5, H * 0.5),
                        vec2(W * 0.5 + MT, H * 0.5 + MT), SR);

    // Soft exterior halo in Cyber's deep pink #ff2bd6 (the panel's magenta
    // bleed in the reference; the 4-slot palette does not expose `deep`, so it
    // is a fixed constant), drawn first so the slab and every mark cover their
    // inner part: quadratic falloff over GLOW_REACH px outside the rounded
    // slab edge, never inside the hole.
    float g = sd > 0.0 ? pow(max(0.0, 1.0 - sd / GLOW_REACH), 2.0) * GLOW_STRENGTH
                       : 0.0;
    vec4 outc = vec4(CYBER_PINK * g, g);

    float plate = 1.0 - smoothstep(-aa, aa, sd);
    outc = over(outc, vec4(bg * plate, plate));

    // Neon hairline (~1 px) after the fill, in the raw palette accent. A
    // sharper AA (half a pixel) keeps the centre pixel at full coverage, so the
    // edge matches the palette slot exactly instead of blending with the fill.
    float eaa = aa * 0.5;
    float band = smoothstep(-eaa, eaa, sd + OUTLINE)
               - smoothstep(-eaa, eaa, sd - OUTLINE);
    band = clamp(band, 0.0, 1.0);
    outc = over(outc, vec4(acc * band, band));

    // Four L-shaped corner brackets just outside the corners: a soft 5 px glow
    // in the accent at 16% under a crisp 1.7 px minthi core (CyHud brackets).
    for (int c = 0; c < 4; c++) {
        float sx = mod(float(c), 2.0) == 0.0 ? -1.0 : 1.0;
        float sy = float(c) < 2.0 ? -1.0 : 1.0;
        vec2 cp = vec2(sx < 0.0 ? -BR_OFF : W + BR_OFF,
                       sy < 0.0 ? -BR_OFF : H + BR_OFF);
        vec2 a0 = cp + vec2(0.0, -sy * BR_ARM);
        vec2 a1 = cp + vec2(-sx * BR_ARM, 0.0);
        float ds = min(seg_sd(p, a0, cp), seg_sd(p, cp, a1));
        float glow = 1.0 - smoothstep(-aa, aa, ds - BR_GLOW);
        outc = over(outc, vec4(acc * glow * 0.16, glow * 0.16));
        float core = 1.0 - smoothstep(-aa, aa, ds - BR_CORE);
        outc = over(outc, vec4(thi * core, core));
    }

    // Ruler of ticks under the bottom edge: 14 ticks from 22 px in, every 4th
    // long (6 px), the rest short (3 px), 1.1 px wide cyan at 70%. A sharper
    // AA (half a pixel) keeps the centre pixel at full coverage.
    float taa = aa * 0.5;
    for (int k = 0; k < 14; k++) {
        float xc = TICK_START + float(k) * TICK_GAP;
        float len = mod(float(k), 4.0) == 0.0 ? 6.0 : 3.0;
        // Centre each tick on a pixel row: long spans 8.5..14.5, short 9..12.
        float yc = H + TICK_Y + (len == 6.0 ? 3.0 : 2.5);
        float cov = (1.0 - smoothstep(-taa, taa, abs(p.x - xc) - TW))
                  * (1.0 - smoothstep(-taa, taa, abs(p.y - yc) - len * 0.5));
        outc = over(outc, vec4(acc * cov * 0.7, cov * 0.7));
    }

    // Terminal readout at the bottom right: eight 2x3 hex-like blocks cycling
    // through three patterns every 1/7 s, plus a block cursor blinking at
    // 1.7 Hz (the shell's SYS readouts, compacted to blocks).
    float cyc = mod(floor(umbriel_time * 7.0), 3.0);
    float ry = H + 9.0;
    for (int j = 0; j < 8; j++) {
        float on = step(0.45, hash(vec2(float(j), cyc * 7.31 + 1.7)));
        vec2 bc = vec2(W - 44.5 + float(j) * 3.6, ry + 1.5);
        float cov = (1.0 - smoothstep(-aa, aa, abs(p.x - bc.x) - 1.0))
                  * (1.0 - smoothstep(-aa, aa, abs(p.y - bc.y) - 1.5));
        cov *= on;
        outc = over(outc, vec4(thi * cov * 0.6, cov * 0.6));
    }
    float blink = mod(umbriel_time * 1.7, 1.0) < 0.5 ? 0.9 : 0.0;
    vec2 cc = vec2(W - 9.5, H + 10.5);
    float cv = (1.0 - smoothstep(-aa, aa, abs(p.x - cc.x) - 2.0))
             * (1.0 - smoothstep(-aa, aa, abs(p.y - cc.y) - 3.5));
    cv *= blink;
    outc = over(outc, vec4(thi * cv, cv));
    return outc;
}