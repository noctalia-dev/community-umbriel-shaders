// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus

vec2 safeUV(vec2 uv) {
    vec2 inset = 0.5 / max(umbriel_size * umbriel_scale, vec2(1.0));
    return clamp(uv, inset, 1.0 - inset);
}

vec4 field(vec2 uv) {
    return umbriel_sample(safeUV(uv));
}

vec4 glassSample(vec2 uv, float frost) {
    return mix(umbriel_sample_backdrop(uv), umbriel_sample_blurred(uv), frost);
}

// Split in straight colour and keep the centre sample's coverage.
vec4 disperse(vec2 uv, vec2 shift, float frost) {
    vec4 red = glassSample(uv - shift, frost);
    vec4 green = glassSample(uv, frost);
    vec4 blue = glassSample(uv + shift, frost);
    vec3 alpha = max(vec3(red.a, green.a, blue.a), vec3(0.0001));
    return vec4(vec3(red.r, green.g, blue.b) / alpha, green.a);
}

float edgeDepth(vec2 uv) {
    vec2 gap = min(uv, 1.0 - uv) * umbriel_size;
    return min(gap.x, gap.y);
}

const float PI = 3.14159265359;

// Full-pane wavy glass: mirrored normals, pulsing spectrum colour, no bar masks.
const float HEIGHT_SCALE = 135.0;
const float GLASS_BEND = 32.0;
const float COLOUR_STRENGTH = 0.70;
const float CHROMATIC_SHIFT = 2.8;

vec4 backdrop(vec2 uv) {
    vec2 size = max(umbriel_size, vec2(1.0));
    vec4 data = field(uv);
    vec2 d = vec2(7.0) / size;
    vec2 gradient = vec2(field(uv + vec2(d.x, 0.0)).r - field(uv - vec2(d.x, 0.0)).r,
                         field(uv + vec2(0.0, d.y)).r - field(uv - vec2(0.0, d.y)).r) /
                    14.0;
    vec3 normal = normalize(vec3(-gradient * HEIGHT_SCALE, 1.0));
    float depth = edgeDepth(uv);
    // Only displacement tapers at the border; colour covers the entire pane.
    float guard = smoothstep(0.0, 14.0, depth);
    vec2 at = uv - normal.xy * GLASS_BEND * guard / size;
    vec2 split = normal.xy * CHROMATIC_SHIFT * data.b * guard / size;
    float frost = 0.10 + 0.14 * data.b;
    vec4 scene = disperse(at, split, frost);
    vec3 colour = scene.rgb;
    float hue = data.g * 1.35 + 0.15 * data.r;
    vec3 pigment = 0.5 + 0.5 * cos(2.0 * PI * (hue + vec3(0.0, 0.33, 0.67)));
    pigment = mix(pigment, vec3(1.0), 0.12 * data.b);
    colour = mix(colour, pigment, COLOUR_STRENGTH * data.b);
    return vec4(colour * scene.a, scene.a);
}
