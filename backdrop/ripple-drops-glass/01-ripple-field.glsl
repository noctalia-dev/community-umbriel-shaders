// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus

// Signed displacement encoding: exact neutral value in RGBA8 intermediates.
const float FIELD_ZERO = 128.0 / 255.0;
const float FIELD_RANGE = 127.0 / 255.0;
const float MAX_BEND = 40.0;

vec2 encodeBend(vec2 offset) {
    return vec2(FIELD_ZERO) + clamp(offset / MAX_BEND, -1.0, 1.0) * FIELD_RANGE;
}

float edgeDepth(vec2 uv) {
    vec2 gap = min(uv, 1.0 - uv) * umbriel_size;
    return min(gap.x, gap.y);
}

const float PI = 3.14159265359;

float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

vec2 hash22(vec2 p) {
    return vec2(hash21(p), hash21(p + 71.19));
}

// Adapted from window/ripple-drops: more drops, wider packets and stronger lenses.
const int DROP_COUNT = 7;
const float DUTY = 0.85;
const float WAVELENGTH = 28.0;
const float PACKET_WIDTH = 95.0;
const float RIPPLE_BEND = 20.0;

vec4 backdrop(vec2 uv) {
    vec2 size = max(umbriel_size, vec2(1.0));
    float unit = min(size.x, size.y);
    vec2 offset = vec2(0.0);
    float crests = 0.0;
    for (int i = 0; i < DROP_COUNT; ++i) {
        float f = float(i);
        float period = 3.0 + hash21(vec2(f, 0.3)) * 2.0;
        float clock = umbriel_time / period + hash21(vec2(f, 5.7)) * 7.0;
        float life = fract(clock) / DUTY;
        vec2 origin = vec2(0.08) + hash22(vec2(f * 11.0, floor(clock) * 3.19)) * 0.84;
        vec2 delta = (uv - origin) * size;
        float distance = length(delta);
        float front = life * unit * 0.90;
        float envelope = smoothstep(0.0, 0.10, life) * (1.0 - smoothstep(0.65, 1.0, life));
        float band = (distance - front) / PACKET_WIDTH;
        float packet = exp(-band * band) * envelope;
        float wave = sin(2.0 * PI * (distance - front) / WAVELENGTH);
        vec2 dir = delta / max(distance, 0.001);
        offset += dir * wave * packet * RIPPLE_BEND * smoothstep(0.0, 12.0, distance);
        crests += pow(0.5 + 0.5 * cos(2.0 * PI * (distance - front) / WAVELENGTH), 5.0) * packet;
    }
    float depth = edgeDepth(uv);
    offset *= smoothstep(0.0, 20.0, depth);
    return vec4(encodeBend(offset), clamp(crests, 0.0, 1.0), 1.0);
}
