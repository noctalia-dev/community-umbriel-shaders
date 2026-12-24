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

// Cloud density drives a refracting surface instead of an opaque cloud layer.
const float EDGE_BEND = 12.0;
const float HEIGHT_SCALE = 110.0;
const float CLOUD_BEND = 34.0;
const float BULGE_BEND = 22.0;
const float CHROMATIC_SHIFT = 0.70;
const float TRANSMISSION = 0.92;
const float FROST_MIN = 0.12;
const float FROST_MAX = 0.60;
const float COLOUR_STRENGTH = 0.26;

vec4 backdrop(vec2 uv) {
    vec2 size = max(umbriel_size, vec2(1.0));
    float depth = edgeDepth(uv);
    vec4 cloud = field(uv);
    // A broad logical-pixel stencil softens fine slopes and RGBA8 quantization.
    vec2 d = vec2(12.0) / size;
    vec2 gradient = vec2(field(uv + vec2(d.x, 0.0)).r - field(uv - vec2(d.x, 0.0)).r,
                         field(uv + vec2(0.0, d.y)).r - field(uv - vec2(0.0, d.y)).r) /
                    24.0;
    vec3 normal = normalize(vec3(-gradient * HEIGHT_SCALE, 1.0));
    vec2 rim = bevel(uv);
    vec2 lens = rim * EDGE_BEND;
    vec2 folds = (normal.xy * CLOUD_BEND + flow(uv) * BULGE_BEND) * smoothstep(0.0, 24.0, depth);
    vec2 at = uv - (lens + folds) / size;
    float body =
        clamp(smoothstep(0.40, 0.68, cloud.r) + 0.40 * smoothstep(0.28, 0.48, cloud.r), 0.0, 1.0);
    float frost = mix(FROST_MIN, FROST_MAX, body);
    vec2 shift = (rim + normal.xy) * CHROMATIC_SHIFT / size;
    vec4 scene = disperse(at, shift, frost);
    vec3 colour = scene.rgb * TRANSMISSION;
    // Store continuous hue noise in G; apply wrapping here to avoid interpolating seams.
    float hue = cloud.g * 1.6 + umbriel_time * 0.05;
    vec3 pigment = (0.5 + 0.5 * cos(2.0 * PI * (hue + vec3(0.0, 0.33, 0.67)))) * (0.50 + 0.60 * cloud.b);
    pigment = mix(pigment, vec3(1.0), body * cloud.b * 0.15);
    // Retain scenery in dense regions as well as the gaps between billows.
    colour = mix(colour, pigment, COLOUR_STRENGTH * (0.15 + 0.85 * body));
    return vec4(colour * scene.a, scene.a);
}
