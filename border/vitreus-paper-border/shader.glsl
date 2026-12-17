// Vitreus Paper border: the worn cream sheet of the Paper theme round the
// window, following paper.wgsl and the shell's drawer: a torn, deckled fringe
// outside the sheet (0.4 to 7.8 px, each side with its own temper, calm
// stretches and chewed runs), a pale broken line of fibres along the tear, the
// edge rubbed brown to a depth that wanders inward, soft mottling, fibres and
// stains, a soft brown shadow underneath, and the two washi tape strips of the
// settings drawer holding the top corners. The wear and grain continue inside
// the window edge in overlay.glsl (same noise and tone), so border and window
// read as one sheet. Static, palette-aware. Nothing is painted inside the hole.

const vec3 DEEP = vec3(90.0, 77.0, 61.0) / 255.0;       // #5a4d3d Paper deep
const vec3 PAPER_FB = vec3(239.0, 228.0, 205.0) / 255.0; // #efe4cd paper fallback
const vec3 PALE = vec3(1.0, 0.985, 0.94);               // #fffbef torn fibres
const vec3 TAPE_Y = vec3(233.0, 219.0, 168.0) / 255.0;  // #e9dba8 washi yellow
const vec3 TAPE_L = vec3(217.0, 198.0, 230.0) / 255.0;  // #d9c6e6 washi lavender

const float B = 2.0;           // clean margin outside the hole enclosing its corners
const float SR = 6.0;          // corner rounding (Paper corner_rounding 6)
const float ROT_L = -0.13963;  // -8 deg, left tape (settings drawer)
const float ROT_R = -0.03491;  // -2 deg, right tape

// Source-over for premultiplied RGBA: src over dst.
vec4 over(vec4 dst, vec4 src) {
    return src + dst * (1.0 - src.a);
}

// Signed distance to an axis-aligned rounded rectangle centred on the origin.
float rrect_sd(vec2 p, vec2 half, float r) {
    vec2 q = abs(p) - half + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

// Cheap deterministic hash in [0,1) and value noise (after paper.wgsl).
float hash(vec2 q0) {
    vec2 q = fract(q0 * vec2(0.1031, 0.1030));
    q += dot(q, q.yx + vec2(33.33));
    return fract((q.x + q.y) * q.x);
}

float vnoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
               mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

// One side's torn outline, 0 to 1, along a with the side's own key
// (paper.wgsl tear_line): calm stretches, then chewed runs with sharp points.
float tear_line(float a, float key) {
    float temper = 0.4 + 0.6 * vnoise(vec2(key * 0.37, 1.3));
    float busy = smoothstep(0.22, 0.7, vnoise(vec2(a * 0.035, key + 11.0)));
    float slow = vnoise(vec2(a * 0.07, key));
    float mid = vnoise(vec2(a * 0.33, key + 3.7));
    float ridged = 1.0 - abs(2.0 * vnoise(vec2(a * 0.19, key + 6.2)) - 1.0);
    float fine = vnoise(vec2(a * 1.9, key + 9.1));
    float raw = slow * 0.34 + mid * 0.26 + ridged * ridged * 0.26 + fine * 0.14;
    return clamp(raw * mix(0.18, 1.25, busy) * temper + 0.04 * fine, 0.0, 1.0);
}

// The tear outline value (0..1) at p, each side keyed by its own noise and
// tied to the sheet, so border and overlay share the same edge.
float tear_at(vec2 p, float W, float H) {
    float dxl = p.x;
    float dxr = W - p.x;
    float dyt = p.y;
    float dyb = H - p.y;
    float near_v = min(dxl, dxr);
    float near_h = min(dyt, dyb);
    float on_v = smoothstep(-8.0, 8.0, near_h - near_v);
    float key_v = mix(31.0, 7.0, step(dxl, dxr)) * 13.7;
    float key_h = mix(53.0, 19.0, step(dyt, dyb)) * 13.7;
    float tear_v = tear_line(p.y, key_v);
    float tear_h = tear_line(p.x, key_h);
    return mix(tear_h, tear_v, on_v);
}

// The brown edge wear and paper grain (paper.wgsl): rubbed darker from the
// torn outline inward to a depth that wanders along the sides, in patches,
// plus long fibres, soft mottling, a faint stain or two. Returns alpha 0..0.6.
float paper_ink(vec2 p, float W, float H, float tear, float sd_b) {
    float dxl = p.x;
    float dxr = W - p.x;
    float dyt = p.y;
    float dyb = H - p.y;
    float near_v = min(dxl, dxr);
    float near_h = min(dyt, dyb);
    float on_v = smoothstep(-8.0, 8.0, near_h - near_v);
    float key_v = mix(31.0, 7.0, step(dxl, dxr)) * 13.7;
    float key_h = mix(53.0, 19.0, step(dyt, dyb)) * 13.7;
    float reach = 0.4 + 7.4 * tear;
    float into = reach - sd_b;
    float cover = clamp(into + 0.5, 0.0, 1.0);
    float wander = mix(vnoise(vec2(p.x * 0.06, key_h + 5.3)),
                       vnoise(vec2(p.y * 0.06, key_v + 5.3)), on_v);
    float depth = 3.0 + 15.0 * wander * wander + 4.0 * tear;
    float blot = 0.55 + 0.9 * vnoise(p * 0.21);
    float wear = pow(clamp(1.0 - into / depth, 0.0, 1.0), 1.6) * blot;
    float fib = vnoise(vec2(p.x * 0.85, p.y * 0.1))
              * vnoise(vec2(p.x * 0.09, p.y * 0.75));
    float crumple = vnoise(p * 0.045) * 0.6
                  + vnoise(p * 0.13 + vec2(3.0, 8.0)) * 0.4;
    float stain = smoothstep(0.66, 0.92, vnoise(p * 0.017 + vec2(7.0, 2.0)));
    return clamp(wear * 0.34 + fib * 0.07 + (crumple - 0.5) * 0.12
                 + stain * 0.08, 0.0, 0.6) * cover;
}

// One washi strip (settings drawer): pastel fill at 86%, a 1 px deep edge at
// 22%, a white highlight line 1.2 px wide 4 px above its centre at 30%.
vec4 tape(vec4 dst, vec2 p, vec2 c, vec2 half, float rot, vec3 col, float aa) {
    vec2 q = p - c;
    float cr = cos(rot);
    float sr = sin(rot);
    q = vec2(cr * q.x + sr * q.y, -sr * q.x + cr * q.y);
    vec2 e = abs(q) - half;
    float sd = length(max(e, 0.0)) + min(max(e.x, e.y), 0.0);
    float inside = 1.0 - smoothstep(-aa, aa, sd);
    float a = inside * 0.86;
    dst = over(dst, vec4(col * a, a));
    float inner1 = 1.0 - smoothstep(-aa, aa, sd + 1.0);
    float edge = clamp(inside - inner1, 0.0, 1.0) * 0.22;
    dst = over(dst, vec4(DEEP * edge, edge));
    float hl = inside * (1.0 - smoothstep(0.6 - aa, 0.6 + aa, abs(q.y + 4.0)))
             * (1.0 - smoothstep(-aa, aa, abs(q.x) - (half.x - 1.5)));
    float ha = hl * 0.30;
    return over(dst, vec4(vec3(1.0) * ha, ha));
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
    vec3 bg = umbriel_palette_count > 0 ? umbriel_palette_at(0.25).rgb : PAPER_FB;
    vec2 ctr = vec2(W * 0.5, H * 0.5);
    vec2 half = vec2(W * 0.5 + B, H * 0.5 + B);

    // The sheet's rounded body edge and the torn outline outside it.
    float sd_b = rrect_sd(p - ctr, half, SR);
    float tear = tear_at(p, W, H);
    float reach = 0.4 + 7.4 * tear;
    float into = reach - sd_b;
    float cover = clamp(into + 0.5, 0.0, 1.0);

    // Soft brown shadow first, behind the sheet: the 1.5/3.5 px offset of the
    // shell, soft falloff over 9 px at 42%, only beyond the torn silhouette.
    float sd_sh = rrect_sd(p - ctr - vec2(1.5, 3.5), half, SR);
    float sh = sd_sh > 0.0
             ? pow(max(0.0, 1.0 - sd_sh / 9.0), 2.0) * 0.42
               * smoothstep(0.0, 1.5, sd_b - reach)
             : 0.0;
    vec4 outc = vec4(DEEP * sh, sh);

    // The torn fringe: the paper colour at the focused window's 95% opacity,
    // with a pale broken line of fibres where the tear is (paper.wgsl).
    float pale = (1.0 - smoothstep(0.0, 2.4, into))
               * smoothstep(0.25, 0.7, vnoise(p * 0.9)) * cover;
    vec3 paperCol = mix(bg, PALE, pale * 0.75);
    float fa = cover * 0.95;
    outc = over(outc, vec4(paperCol * fa, fa));

    // The brown edge wear and grain over the fringe, continuing inside the
    // window (overlay.glsl, same formula).
    float ga = paper_ink(p, W, H, tear, sd_b);
    outc = over(outc, vec4(DEEP * ga, ga));

    // The two washi strips of the settings drawer, holding the top corners.
    outc = tape(outc, p, vec2(24.3, 2.0 - B), vec2(48.6, 9.5), ROT_L, TAPE_Y, aa);
    outc = tape(outc, p, vec2(W - 94.5, 6.0 - B), vec2(37.8, 9.5), ROT_R, TAPE_L, aa);
    return outc;
}
