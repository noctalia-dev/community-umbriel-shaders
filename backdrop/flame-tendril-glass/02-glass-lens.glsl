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

const float PI = 3.14159265359;

float phase(float rate) {
    return mod(umbriel_time * rate, 2.0 * PI);
}

// Rising tendrils form curved glass surfaces that refract the real backdrop.
const float EDGE_BEND = 7.0;
const float HEIGHT_SCALE = 90.0;
const float TENDRIL_BEND = 30.0;
const float NORMAL_SPACING = 8.0;
const float CHROMATIC_SHIFT = 0.65;
const float FROST_BASE = 0.08;
const float FROST_TENDRIL = 0.18;
const float FLAME_TINT = 0.58;
const float FLICKER_SPEED = 7.0;
const float TRANSMISSION = 0.97;

vec4 backdrop(vec2 uv) {
    vec2 size = max(umbriel_size, vec2(1.0));
    float depth = edgeDepth(uv);
    vec4 tendril = field(uv);
    vec2 d = vec2(NORMAL_SPACING) / size;
    vec2 slope = vec2(field(uv + vec2(d.x, 0.0)).r - field(uv - vec2(d.x, 0.0)).r,
                      field(uv + vec2(0.0, d.y)).r - field(uv - vec2(0.0, d.y)).r) /
                 (2.0 * NORMAL_SPACING);
    vec3 normal = normalize(vec3(-slope * HEIGHT_SCALE, 1.0));
    vec2 rim = bevel(uv);
    vec2 edgeLens = rim * EDGE_BEND;
    vec2 tendrilLens = normal.xy * TENDRIL_BEND * smoothstep(0.0, 16.0, depth);
    vec2 at = uv - (edgeLens + tendrilLens) / size;
    vec2 shift = (normal.xy + rim) * CHROMATIC_SHIFT / size;
    float frost = FROST_BASE + FROST_TENDRIL * tendril.r;
    vec4 scene = disperse(at, shift, frost);
    vec3 colour = scene.rgb;
    // Temperature and spatially staggered flicker colour the refracted glass.
    // Keep at least 42% of the refracted scene even at the strongest flame tint.
    float flutter = 0.65 * sin(phase(FLICKER_SPEED) + uv.x * 23.0 + tendril.r * 5.0) +
                    0.35 * sin(phase(FLICKER_SPEED * 1.73) - uv.x * 37.0 + uv.y * 11.0);
    float flicker = 0.78 + 0.22 * flutter;
    float heat = clamp(tendril.b + 0.16 * flutter, 0.0, 1.0);
    vec3 flame = mix(vec3(0.85, 0.035, 0.008), vec3(1.0, 0.30, 0.015), smoothstep(0.12, 0.48, heat));
    flame = mix(flame, vec3(1.0, 0.72, 0.08), smoothstep(0.42, 0.78, heat));
    flame = mix(flame, vec3(1.0, 0.94, 0.62), smoothstep(0.82, 1.0, heat));
    float coverage = clamp(tendril.g * 0.85 + tendril.r * 0.15, 0.0, 1.0);
    colour = mix(colour * TRANSMISSION, flame, FLAME_TINT * coverage * flicker);
    return vec4(colour * scene.a, scene.a);
}
