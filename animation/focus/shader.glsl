// SPDX-FileCopyrightText: Justin Garza
// SPDX-License-Identifier: GPL-3.0-or-later
//
// Focus: ported from Burn-My-Windows (resources/shaders/focus.frag) to Umbriel.
// The blur kernel is new; Burn-My-Windows' shared blur helper is not included.

// Blur radius in logical pixels when the window is fully out of focus. Try 8-80.
const float BLUR_RADIUS = 80.0;

// Texture samples per pixel. More is smoother and costs more. Try 32-128.
const int BLUR_SAMPLES = 64;

const float GOLDEN_ANGLE = 2.39996323;

float focus_ease_sine(float t) { return 0.5 - 0.5 * cos(3.14159265 * t); }

float focus_ease_cubic(float t) {
    float u = 2.0 - 2.0 * t;
    return t < 0.5 ? 4.0 * t * t * t : 1.0 - 0.5 * u * u * u;
}

// Gaussian-weighted disc, sampled along a golden-angle spiral.
vec4 focus_blur(vec2 uv, float radius) {
    vec4 sum = vec4(0.0);
    float total = 0.0;
    for (int i = 0; i < BLUR_SAMPLES; i++) {
        float area = (float(i) + 0.5) / float(BLUR_SAMPLES);
        float angle = float(i) * GOLDEN_ANGLE;
        vec2 offset = vec2(cos(angle), sin(angle)) * sqrt(area) * radius;
        float weight = exp(-2.0 * area);
        sum += umbriel_sample(uv + offset / umbriel_size) * weight;
        total += weight;
    }
    return sum / total;
}

vec4 animation(vec2 uv) {
    // 0 = invisible and out of focus, 1 = visible and sharp.
    float t = umbriel_direction > 0.0 ? umbriel_clamped_progress
                                      : 1.0 - umbriel_clamped_progress;
    float alpha = focus_ease_cubic(t);
    // Skip the blur while the window is too faint to see.
    if (alpha < 0.001) return vec4(0.0);
    float radius = BLUR_RADIUS * (1.0 - focus_ease_sine(t));
    // Below a fraction of a pixel, use the untouched window so it ends exactly sharp.
    vec4 color = radius < 0.1 ? umbriel_sample(uv) : focus_blur(uv, radius);
    return color * alpha;
}
