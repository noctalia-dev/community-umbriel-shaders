// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus

// Distances in logical pixels. Match SPACING to the horizontal pass.
const float SPACING = 3.0;
const float EDGE_BEND = 41.6;
const float BULGE_BEND = 38.0;
const float CHROMATIC_SHIFT = 0.65;
const float TRANSMISSION = 0.62;
const float PI = 3.14159265359;

float phase(float rate) {
    return mod(umbriel_time * rate, 2.0 * PI);
}

// Four drifting domes. Their combined slope moves the scene under the pane.
const float FLOW_SPEED = 0.10;

vec2 flow(vec2 uv) {
    vec2 size = max(umbriel_size, vec2(1.0));
    float radius = clamp(min(size.x, size.y) * 0.26, 95.0, 250.0);
    vec2 slope = vec2(0.0);
    for (int i = 0; i < 4; ++i) {
        float f = float(i);
        vec2 center = vec2(mod(f, 2.0) - 0.5, floor(f / 2.0) - 0.5) * size * vec2(0.54, 0.56);
        center += vec2(sin(phase(FLOW_SPEED * (0.7 + f * 0.11)) + f * 1.8),
                       cos(phase(FLOW_SPEED * (0.6 + f * 0.09)) + f * 2.3)) *
                  radius * 0.30;
        vec2 delta = (uv - 0.5) * size - center;
        float r = radius * (0.90 + 0.12 * f);
        float dome = exp(-dot(delta, delta) / (r * r));
        float amplitude = 78.0 * (0.62 + 0.22 * sin(phase(FLOW_SPEED * 0.8) + f * 2.0));
        slope += 2.0 * amplitude * dome * delta / (r * r);
    }
    return normalize(vec3(slope, 1.0)).xy;
}

// Bend towards the interior on each axis. Short panes get a narrower bevel.
vec2 bevel(vec2 uv) {
    vec2 gap = min(uv, 1.0 - uv) * umbriel_size;
    vec2 width = clamp(umbriel_size * 0.22, vec2(1.0), vec2(72.0));
    vec2 weight = 1.0 - smoothstep(vec2(0.0), width, gap);
    return sign(uv - 0.5) * weight * weight;
}

float edgeDepth(vec2 uv) {
    vec2 gap = min(uv, 1.0 - uv) * umbriel_size;
    return min(gap.x, gap.y);
}

vec2 safeUV(vec2 uv) {
    vec2 inset = 0.5 / max(umbriel_size * umbriel_scale, vec2(1.0));
    return clamp(uv, inset, 1.0 - inset);
}

vec4 field(vec2 uv) {
    return umbriel_sample(safeUV(uv));
}

vec4 vertical(vec2 uv) {
    vec2 dy = vec2(0.0, SPACING / max(umbriel_size.y, 1.0));
    vec4 inner = field(uv - dy) + field(uv + dy);
    vec4 outer = field(uv - 2.0 * dy) + field(uv + 2.0 * dy);
    return (6.0 * field(uv) + 4.0 * inner + outer) / 16.0;
}

vec4 backdrop(vec2 uv) {
    vec2 size = max(umbriel_size, vec2(1.0));
    vec2 rim = bevel(uv);
    vec2 motion = flow(uv) * smoothstep(0.0, 24.0, edgeDepth(uv));
    vec2 at = uv - (rim * min(vec2(EDGE_BEND), 0.35 * size) + motion * BULGE_BEND) / size;
    vec2 shift = (rim + motion) * CHROMATIC_SHIFT / size;
    vec4 red = vertical(at - shift);
    vec4 green = vertical(at);
    vec4 blue = vertical(at + shift);
    vec3 alpha = max(vec3(red.a, green.a, blue.a), vec3(0.0001));
    vec3 colour = vec3(red.r, green.g, blue.b) / alpha;
    return vec4(colour * TRANSMISSION * green.a, green.a);
}
