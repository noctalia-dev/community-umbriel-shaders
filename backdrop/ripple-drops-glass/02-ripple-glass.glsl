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

// Signed displacement encoding: exact neutral value in RGBA8 intermediates.
const float FIELD_ZERO = 128.0 / 255.0;
const float FIELD_RANGE = 127.0 / 255.0;
const float MAX_BEND = 40.0;

vec2 decodeBend(vec2 packedValue) {
    return (packedValue - vec2(FIELD_ZERO)) * MAX_BEND / FIELD_RANGE;
}

// Strong overlapping clear-water lenses with cool crest highlights.
vec4 backdrop(vec2 uv) {
    vec2 size = max(umbriel_size, vec2(1.0));
    vec4 data = field(uv);
    vec2 offset = decodeBend(data.rg);
    vec2 at = uv - offset / size;
    vec2 split = offset / max(length(offset), 0.001) * 1.2 * data.b / size;
    vec4 scene = disperse(at, split, 0.10);
    vec3 colour = scene.rgb;
    colour = mix(colour, vec3(0.68, 0.88, 1.0), 0.14 * data.b);
    return vec4(colour * scene.a, scene.a);
}
