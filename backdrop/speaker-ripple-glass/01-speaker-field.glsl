// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus

// Continuous mirrored audio waves. R: height, G: hue, B: colour activity.
// All motion follows the live spectrum; there is no independent travel clock.
const float AUDIO_GAIN = 2.4;
const float NOISE_FLOOR = 0.008;
const float WAVE_SCALE = 12.0;
const float AUDIO_EXCURSION = 6.0;

float bandLevel(float position) {
    return clamp((umbriel_audio_spectrum(position) - NOISE_FLOOR) * AUDIO_GAIN, 0.0, 1.0);
}

float softBand(float position) {
    return (bandLevel(position - 0.045) + 2.0 * bandLevel(position - 0.022) + 3.0 * bandLevel(position) +
            2.0 * bandLevel(position + 0.022) + bandLevel(position + 0.045)) /
           9.0;
}

vec4 backdrop(vec2 uv) {
    if (umbriel_audio_available() < 0.5)
        return vec4(0.5, 0.5, 0.0, 1.0);
    vec3 total = vec3(0.0), peak = vec3(0.0);
    for (int i = 0; i < 64; ++i) {
        float value = bandLevel(float(i) / 63.0);
        if (i < 16) {
            total.x += value;
            peak.x = max(peak.x, value);
        } else if (i < 40) {
            total.y += value;
            peak.y = max(peak.y, value);
        } else {
            total.z += value;
            peak.z = max(peak.z, value);
        }
    }
    vec3 bands = max(total / vec3(16.0, 24.0, 24.0), peak * 0.40);
    float energy = sqrt(max(bands.x, max(bands.y, bands.z)));
    if (energy < 0.001)
        return vec4(0.5, 0.5, 0.0, 1.0);
    vec2 p = (uv - 0.5) * 2.0;
    // Smooth bilateral mirroring avoids hard folds at either centre line.
    // Window-relative coordinates keep the field across wide and tall panes.
    vec2 m = sqrt(p * p + vec2(0.0025)) - vec2(0.05);
    float radius = length(m * vec2(0.92, 1.0));
    float frequency = clamp(0.06 + 0.52 * m.x + 0.30 * m.y, 0.0, 1.0);
    float local = sqrt(softBand(frequency));
    vec3 pulse = sqrt(bands);
    // Broad folds interrupt regular ring spacing; local bands push each fold.
    float warp = 2.4 * sin(m.x * 3.1 - m.y * 2.7 + pulse.y * 2.2) +
                 1.25 * sin(m.y * 4.3 + m.x * 1.6 + pulse.z * 2.6);
    float wavePhase = radius * WAVE_SCALE + warp - AUDIO_EXCURSION * pulse.x - 3.0 * local;
    float primary = sin(wavePhase);
    float secondary = sin(wavePhase * 0.63 + m.x * 3.8 - m.y * 2.4 + pulse.z * 3.0);
    float height = 0.5 + 0.46 * energy * (primary * 0.68 + secondary * 0.32);
    float crest = 0.5 + 0.5 * (primary * 0.65 + secondary * 0.35);
    // Audio changes colour inside each wave, not just its overall brightness.
    float hue = 0.5 + 0.25 * sin(m.x * 3.4 - m.y * 2.6 + local * 4.0 + pulse.y * 3.0) +
                0.20 * sin(wavePhase * 0.58 + pulse.z * 5.0);
    // A continuous colour floor reaches the borders and fills the troughs.
    float activity = energy * (0.32 + 0.68 * crest) * (0.75 + 0.25 * local);
    return vec4(height, hue, activity, 1.0);
}
