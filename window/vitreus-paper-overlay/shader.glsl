// Vitreus Paper window overlay: the inner half of the one sheet, paired with
// shader.glsl. A light 5% wash of the window-background paper colour unites
// the content with the sheet, then the same brown edge wear, fibres, soft
// mottling and stains as the border continue inward from the window edge
// (the same tear outline and tone, so the worn band crosses the seam without
// a step), and the two washi tape strips continue over the top corners. The
// sheet looks like the Paper theme's drawers and the settings panel. Static,
// palette-aware, legible; source alpha preserved. GLSL ES 1.00.

const vec3 DEEP = vec3(90.0, 77.0, 61.0) / 255.0;       // #5a4d3d Paper deep
const vec3 PAPER_FB = vec3(239.0, 228.0, 205.0) / 255.0; // #efe4cd paper fallback
const vec3 TAPE_Y = vec3(233.0, 219.0, 168.0) / 255.0;  // #e9dba8 washi yellow
const vec3 TAPE_L = vec3(217.0, 198.0, 230.0) / 255.0;  // #d9c6e6 washi lavender

const float B = 2.0;           // clean margin outside the hole (matches border)
const float SR = 6.0;          // corner rounding (Paper corner_rounding 6)
const float ROT_L = -0.13963;  // -8 deg, left tape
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

// One side's torn outline, 0 to 1 (paper.wgsl tear_line), identical to the
// border's so the tear and wear line up across the window edge.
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

// The tear outline value (0..1) at p, each side keyed by its own noise.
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

vec4 window(vec2 uv) {
    vec4 s = umbriel_sample(uv); // premultiplied window pixels underneath
    vec2 p = uv * umbriel_size;  // logical px from the window's top-left
    float W = umbriel_size.x;
    float H = umbriel_size.y;
    float aa = 1.0 / max(umbriel_scale, 0.01);
    vec3 paper = umbriel_palette_count > 0 ? umbriel_palette_at(0.25).rgb
                                           : PAPER_FB;
    vec2 ctr = vec2(W * 0.5, H * 0.5);

    // A light 5% wash of the sheet's paper colour over the content, so an app
    // background joins the sheet instead of sitting on it.
    s = over(s, vec4(paper * 0.05, 0.05));

    // The same edge wear and grain as the border, continuing inward from the
    // torn outline: a worn brown band that fades over 3..22 px, mottling and
    // stains, all subtle enough to keep content legible.
    float sd_b = rrect_sd(p - ctr, vec2(W * 0.5 + B, H * 0.5 + B), SR);
    float tear = tear_at(p, W, H);
    float ga = paper_ink(p, W, H, tear, sd_b);
    vec4 outc = over(s, vec4(DEEP * ga, ga));

    // The washi strips continue over the top corners of the window (the same
    // geometry as the border, so the two halves read as one strip).
    outc = tape(outc, p, vec2(24.3, 2.0 - B), vec2(48.6, 9.5), ROT_L, TAPE_Y, aa);
    outc = tape(outc, p, vec2(W - 94.5, 6.0 - B), vec2(37.8, 9.5), ROT_R, TAPE_L, aa);
    return outc;
}
