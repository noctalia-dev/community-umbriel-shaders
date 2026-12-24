// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus

// Adapted from window/rorschach2 (MIT). R: thickness; G: dark glass coverage.
float blot_hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float blot_noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = blot_hash(i), b = blot_hash(i + vec2(1.0, 0.0));
    float d = blot_hash(i + vec2(0.0, 1.0)), e = blot_hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(d, e, f.x), f.y);
}

float blot_fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 4; i++) {
        v += a * blot_noise(p);
        p *= 2.0;
        a *= 0.5;
    }
    return v;
}

const float MORPH = 0.55;

// Domain-warped blot_fbm, drifting slowly — warping the lookup by another moving blot_fbm is what
// gives the blot its oozing, organic tendrils instead of round noise bubbles.
float blot(vec2 q) {
    float t = umbriel_time * MORPH;
    vec2 w = vec2(blot_fbm(q + vec2(0.0, t * 0.11) + 3.7), blot_fbm(q + vec2(t * 0.09, 0.0) + 1.3));
    return blot_fbm(q + 2.2 * w + vec2(0.0, t * 0.03));
}

vec4 backdrop(vec2 uv) {
    vec2 size = max(umbriel_size, vec2(1.0));
    vec2 p = (uv - 0.5) * vec2(size.x / size.y, 1.0);
    vec2 q = vec2(abs(p.x), p.y) * 3.0;
    float n = (blot(q) - 0.47) + 0.10 * (blot_noise(q * 9.0 + umbriel_time * 0.2) - 0.5);
    float radius = 0.65 * max(0.55 + 0.05 * sin(umbriel_time * 0.21) + 1.1 * n, 0.15);
    // A second mirrored field opens channels so lobes can split and reconnect.
    float pinch = (blot(q * 1.2 + vec2(7.3, 1.9)) - 0.39) * 1.4;
    float signedEdge = min(radius - length(p), pinch);
    float thickness = smoothstep(-0.025, 0.14, signedEdge);
    float body = smoothstep(-0.012, 0.012, signedEdge);
    return vec4(thickness, body, 0.0, 1.0);
}
