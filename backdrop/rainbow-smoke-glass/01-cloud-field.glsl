// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus

// Adapted from window/rainbow-smoke/shader.glsl.
// R: density, G: continuous hue noise, B: lighting; alpha is opaque data.
float vapour_hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vapour_noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = vapour_hash(i);
    float b = vapour_hash(i + vec2(1.0, 0.0));
    float c = vapour_hash(i + vec2(0.0, 1.0));
    float d = vapour_hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float vapour_fbm(vec2 p) {
    float v = 0.0;
    float amp = 0.5;
    for (int i = 0; i < 4; i++) {
        v += amp * vapour_noise(p);
        p = p * 2.03 + vec2(1.7, 9.2);
        amp *= 0.5;
    }
    return v;
}

const float CHURN = 0.32;
const float RISE = 0.08;

vec4 backdrop(vec2 uv) {
    float t = umbriel_time;
    float aspect = umbriel_size.x / max(umbriel_size.y, 1.0);
    vec2 rel = vec2(uv.x * aspect, uv.y) - vec2(aspect * 0.5, 0.45);
    vec2 p = rel * 2.6;
    vec2 q = vec2(vapour_fbm(p * 0.8 + vec2(0.0, t * CHURN)),
                  vapour_fbm(p * 0.8 + vec2(5.2, -t * CHURN * 0.85)));
    vec2 wp = p + (q - 0.5) * 0.75 * 2.8 + vec2(0.0, t * RISE);
    float n = vapour_fbm(wp);
    float density = n * 0.95 * (1.05 - 0.20 * smoothstep(0.1, 0.9, length(rel)));
    float lit = clamp(0.62 + (n - vapour_fbm(wp + vec2(0.0, -0.35))) * 2.2, 0.30, 1.0);
    float hue = vapour_fbm(wp * 1.1 + vec2(7.3, 2.1));
    return vec4(density, hue, lit, 1.0);
}
