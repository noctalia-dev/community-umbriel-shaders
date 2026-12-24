// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus

// Adapted from window/pink-purple-clouds/shader.glsl.
// R: height/density, G: pink-purple mix, B: lighting. Alpha is opaque data.
float cloud_hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

float cloud_noise(vec2 p) {
    vec2 cell = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(cloud_hash(cell), cloud_hash(cell + vec2(1.0, 0.0)), f.x),
               mix(cloud_hash(cell + vec2(0.0, 1.0)), cloud_hash(cell + vec2(1.0)), f.x), f.y);
}

float cloud_fbm(vec2 p) {
    float value = 0.0, weight = 0.5;
    for (int octave = 0; octave < 4; octave++) {
        value += cloud_noise(p) * weight;
        p = mat2(0.80, -0.60, 0.60, 0.80) * p * 2.03 + vec2(7.1, 3.8);
        weight *= 0.5;
    }
    return value;
}

vec2 cloud_curl(vec2 p, vec2 center, float strength) {
    vec2 q = p - center;
    float angle = strength * exp(-dot(q, q) * 0.48);
    return center + mat2(cos(angle), -sin(angle), sin(angle), cos(angle)) * q;
}

vec4 backdrop(vec2 uv) {
    float t = umbriel_time;
    float aspect = umbriel_size.x / max(umbriel_size.y, 1.0);
    vec2 p = (uv - 0.5) * vec2(aspect, 1.0) * 3.6;
    p = cloud_curl(p, vec2(-0.65, 0.25), 1.9 * sin(t * 0.16) + 1.3);
    p = cloud_curl(p, vec2(0.95, -0.45), -1.6 * cos(t * 0.13) - 1.0);
    vec2 q =
        vec2(cloud_fbm(p * 0.75 + vec2(0.0, t * 0.12)), cloud_fbm(p * 0.75 + vec2(5.2, -t * 0.105)));
    vec2 warp = p + (q - 0.47) * 2.8 + vec2(0.0, t * 0.045);
    vec2 folds = vec2(cloud_fbm(warp + vec2(1.7, t * 0.035)), cloud_fbm(warp + vec2(8.3, -t * 0.05)));
    vec2 domain = warp + (folds - 0.47) * 1.65;
    float density = cloud_fbm(domain);
    float light_sample = cloud_fbm(domain + vec2(-0.12, -0.20));
    float lit = clamp(0.56 + (density - light_sample) * 2.8, 0.1, 1.0);
    float hue = smoothstep(0.27, 0.68, cloud_fbm(domain * 0.62 + vec2(13.2, 4.6)));
    return vec4(density, hue, lit, 1.0);
}
