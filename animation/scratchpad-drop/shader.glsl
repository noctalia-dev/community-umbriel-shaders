// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Carlos Ferrabone (broli)
// Keep UVs unshifted so modal blur backdrops don't slide.
const float feather = 0.02;

vec4 animation(vec2 uv) {
    float visible = umbriel_direction > 0.0 ? umbriel_clamped_progress : 1.0 - umbriel_clamped_progress;
    float edge = mix(-feather, 1.0 + feather, visible);
    if (uv.y >= edge + feather) return vec4(0.0);
    float mask = 1.0 - smoothstep(edge - feather, edge + feather, uv.y);
    return umbriel_sample(uv) * mask;
}
