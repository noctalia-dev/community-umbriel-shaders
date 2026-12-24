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

// Bend towards the interior on each axis. Short panes get a narrower bevel.
vec2 bevel(vec2 uv) {
    vec2 gap = min(uv, 1.0 - uv) * umbriel_size;
    vec2 width = clamp(umbriel_size * 0.22, vec2(1.0), vec2(72.0));
    vec2 weight = 1.0 - smoothstep(vec2(0.0), width, gap);
    return sign(uv - 0.5) * weight * weight;
}

// Dark transparent pools with a thick lens at their moving boundary.
const float BLOT_BEND = 38.0;
const float BLOT_TRANSMISSION = 0.38;
const float FROST = 0.35;

vec4 backdrop(vec2 uv) {
    vec2 size = max(umbriel_size, vec2(1.0));
    vec4 blotData = field(uv);
    vec2 d = vec2(6.0) / size;
    vec2 gradient = vec2(field(uv + vec2(d.x, 0.0)).r - field(uv - vec2(d.x, 0.0)).r,
                         field(uv + vec2(0.0, d.y)).r - field(uv - vec2(0.0, d.y)).r) /
                    12.0;
    vec3 normal = normalize(vec3(-gradient * 120.0, 1.0));
    float depth = edgeDepth(uv);
    vec2 offset = normal.xy * BLOT_BEND * smoothstep(0.0, 18.0, depth) + bevel(uv) * 5.0;
    vec2 at = uv - offset / size;
    vec2 split = normal.xy * 0.90 / size;
    float frost = 0.06 + FROST * blotData.r;
    vec4 scene = disperse(at, split, frost);
    vec3 colour = scene.rgb;
    colour *= mix(vec3(0.96), vec3(0.74, 0.81, 1.0) * BLOT_TRANSMISSION, blotData.g);
    // A restrained rim follows curvature; it does not fill the blot with pigment.
    colour += vec3(0.55, 0.65, 0.85) * 0.025 * length(normal.xy);
    return vec4(colour * scene.a, scene.a);
}
