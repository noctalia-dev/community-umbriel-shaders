// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus

// Adapted from window/fire-tendrils/shader.glsl by Barrulus (MIT).
// R: smooth glass thickness, G: flame body, B: temperature, A: opaque data.
float flame_hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float flame_noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = flame_hash(i), b = flame_hash(i + vec2(1.0, 0.0));
    float d = flame_hash(i + vec2(0.0, 1.0)), e = flame_hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(d, e, f.x), f.y);
}

float flame_fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 4; i++) {
        v += a * flame_noise(p);
        p *= 2.0;
        a *= 0.5;
    }
    return v;
}

const float FLAME_HEIGHT = 0.40;
const float THRESH = 0.40;
const float SLOPE = 0.36;
const float WARP = 2.0;
const float XFREQ = 10.0;
const float YFREQ = 3.4;
const float RISE = 1.6;
const float BREAK = 0.17;

vec4 backdrop(vec2 uv) {
    float h = 1.0 - uv.y;
    if (h > FLAME_HEIGHT * 2.0)
        return vec4(0.0, 0.0, 0.0, 1.0);
    float t = umbriel_time;
    float x = uv.x * umbriel_size.x / max(umbriel_size.y, 1.0);
    float hn = h / FLAME_HEIGHT;
    vec2 q = vec2(x * XFREQ, h * YFREQ - t * RISE);
    vec2 w = vec2(flame_fbm(q * 0.6 + vec2(0.0, -t * 0.60) + 3.7),
                  flame_fbm(q * 0.6 + vec2(t * 0.24, -t * 0.45) + 1.3));
    float n = flame_fbm(q + WARP * w);
    n += BREAK * (flame_noise(q * 3.5 + vec2(0.0, -t * 2.4)) - 0.5);
    n *= 0.95 + 0.05 * sin(t * 9.0 + x * 5.0);
    float threshold = THRESH + pow(max(hn, 0.0), 0.75) * SLOPE - (1.0 - smoothstep(0.0, 0.05, h)) * 0.12;
    // Smooth the height profile, retaining pinching tongues and detached tips.
    // The body mask keeps the original sharper flame silhouette.
    float fade = 1.0 - smoothstep(FLAME_HEIGHT * 1.8, FLAME_HEIGHT * 2.0, h);
    float thickness = smoothstep(threshold - 0.12, threshold + 0.24, n) * fade;
    float body = smoothstep(threshold - 0.022, threshold + 0.022, n) * fade;
    float d = clamp((n - threshold) / 0.22, 0.0, 1.0);
    float temp = (0.55 + 0.45 * d) * (1.0 - smoothstep(0.0, 1.25, hn) * 0.85);
    return vec4(thickness, body, temp, 1.0);
}
