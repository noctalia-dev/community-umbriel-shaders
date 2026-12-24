// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus

// Horizontal binomial filter. The second pass completes the blur at the refracted coordinates.
const float SPACING = 1.2;

vec4 backdrop(vec2 uv) {
    vec2 dx = vec2(SPACING / max(umbriel_size.x, 1.0), 0.0);
    vec4 centre = umbriel_sample_backdrop(uv);
    vec4 inner = umbriel_sample_backdrop(uv - dx) + umbriel_sample_backdrop(uv + dx);
    vec4 outer = umbriel_sample_backdrop(uv - 2.0 * dx) + umbriel_sample_backdrop(uv + 2.0 * dx);
    return (6.0 * centre + 4.0 * inner + outer) / 16.0;
}
