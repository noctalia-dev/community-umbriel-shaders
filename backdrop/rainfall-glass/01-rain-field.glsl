// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus

// Signed displacement encoding: exact neutral value in RGBA8 intermediates.
const float FIELD_ZERO = 128.0 / 255.0;
const float FIELD_RANGE = 127.0 / 255.0;
const float MAX_BEND = 40.0;

vec2 encodeBend(vec2 offset) {
    return vec2(FIELD_ZERO) + clamp(offset / MAX_BEND, -1.0, 1.0) * FIELD_RANGE;
}

float edgeDepth(vec2 uv) {
    vec2 gap = min(uv, 1.0 - uv) * umbriel_size;
    return min(gap.x, gap.y);
}

// Adapted from window/rainfall (MIT). RG: lens offsets, B: clear wet areas.
float smoothstep_any_order(float a, float b, float x) {
    if (abs(a - b) < 0.000001)
        return step(a, x); // zero-radius dormant droplets
    return a > b ? 1.0 - smoothstep(b, a, x) : smoothstep(a, b, x);
}

float rain_hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

vec2 rain_hash2(vec2 p) {
    return vec2(rain_hash(p), rain_hash(p + 19.19));
}

const float REFRACT = 1.35;
const float BUILDUP = 1.0;

vec4 backdrop(vec2 uv) {
    float ar = umbriel_size.x / max(umbriel_size.y, 1.0);
    float t = umbriel_time;
    vec2 a = vec2(uv.x * ar, uv.y);
    vec2 off = vec2(0.0);
    float wet = 0.0;
    // --- running drops: two depth layers of falling tracks ---------------------------
    for (int i = 0; i < 2; i++) {
        float fi = float(i);
        float colW = 0.16 - fi * 0.06; // track width (height units)
        float ci = floor(a.x / colW);
        float rnd = rain_hash(vec2(ci, 3.7 + fi * 11.0));
        float spd = 0.10 + 0.18 * rain_hash(vec2(ci, 9.3 + fi));
        float dy = fract(rnd * 13.7 + t * spd); // drop y: runs top -> bottom

        float bx = (ci + 0.5) * colW + (rnd - 0.5) * colW * 0.4; // track centre
        float wigA = colW * 0.18;
        float px = bx + sin(a.y * 18.0 + rnd * 6.28) * wigA; // path x at this height

        // the drop itself: a slightly elongated lens
        float r = (0.014 - fi * 0.003) * (0.8 + 0.4 * rnd);
        vec2 d = vec2(a.x - px, (a.y - dy) * 0.85);
        float drop = smoothstep_any_order(r, r * 0.5, length(d));
        off -= (d / max(r, 0.0001)) * drop * 0.020 * REFRACT;

        // the trail: shrinking beads left behind on the wiggly path above the drop
        float rowY = (floor(a.y * 70.0) + 0.5) / 70.0;
        float pxb = bx + sin(rowY * 18.0 + rnd * 6.28) * wigA;
        float fade = smoothstep_any_order(dy - 0.30, dy, a.y) * step(a.y, dy);
        float rb = r * (0.25 + 0.45 * rain_hash(vec2(ci, rowY * 91.0))) * fade;
        vec2 db = vec2(a.x - pxb, (a.y - rowY) * 1.2);
        float bead = smoothstep_any_order(rb, rb * 0.4, length(db)) * step(0.001, rb);
        off -= (db / max(rb, 0.0001)) * bead * 0.006 * REFRACT;

        // The swept path stays clearer behind each falling lens.
        float trail = (1.0 - smoothstep(r * 0.35, r * 1.1, abs(a.x - px))) * fade;
        wet = max(wet, max(max(drop, bead * 0.8), trail * 0.9));
    }

    // --- clinging droplets: the slow build-up on the pane ----------------------------
    for (int i = 0; i < 2; i++) {
        float fi = float(i);
        float sc = 22.0 + fi * 16.0;
        vec2 g = a * sc + fi * 13.1;
        vec2 id = floor(g);
        vec2 f = fract(g) - 0.5;
        float on = step(1.0 - 0.5 * BUILDUP, rain_hash(id + 1.3));
        vec2 p = (rain_hash2(id + 7.7) - 0.5) * 0.6;
        float rn = rain_hash(id + 4.4);
        float life = fract(rn + t * 0.02); // grow, sit, clear, repeat
        float sz = smoothstep_any_order(0.0, 0.35, life) * smoothstep_any_order(1.0, 0.8, life);
        float rad = (0.10 + 0.22 * rn) * sz * on;
        vec2 d2 = f - p;
        float m = smoothstep_any_order(rad, rad * 0.55, length(d2)) * step(0.001, rad);
        off -= (d2 / max(rad, 0.0001)) * m * 0.010 * REFRACT;
        wet = max(wet, m * 0.7);
    }

    vec2 size = max(umbriel_size, vec2(1.0));
    float depth = edgeDepth(uv);
    off *= smoothstep(0.0, 8.0, depth);
    return vec4(encodeBend(off * size.y), clamp(wet, 0.0, 1.0), 1.0);
}
