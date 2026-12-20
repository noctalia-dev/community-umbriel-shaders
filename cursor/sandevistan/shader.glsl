// SPDX-License-Identifier: MIT
// Copyright (c) 2026 SKAND9337
// Sandevistan afterimages: fast movement leaves crisp, frozen copies of the pointer whose
// colour drifts through the palette, then dissolves from the oldest end.

const int POINTER_SHAPE = 0;      // 0 = standard arrow, 1 = hollow triangle (Marathon style).
const float POINTER_SIZE = 24.0;  // Match [input.cursor] size, in logical pixels.
const float LIFE = 0.90;          // Seconds a copy lasts; stay below 2.
const float MAX_LENGTH = 600.0;   // Longest trail, in logical pixels along the path; its last third fades.
const float HOLD = 0.55;          // Fraction of LIFE before a copy starts dissolving.
const float OPACITY = 0.90;       // 0..1.
const float FILL = 0.55;          // 0..1, how brightly the inside of the pointer is tinted.
const float SPACING = 20.0;       // Logical pixels between copies.
const float MIN_SPEED = 450.0;    // Logical pixels per second; slower movement leaves nothing.
const float GREEN_FILTER = 0.50;  // 0..1, how strongly the copies are graded towards a murky green.
const float COLOUR_CYCLE = 60.0 / 92.0; // Seconds per trip through the palette; must divide 60 evenly.
const float MAX_JUMP = 900.0;     // Longer gaps between samples are treated as pointer warps.
const int COPIES = 8;             // Most copies per path segment.

// Cyan, blue, purple, red, amber, lime, green, teal, and round again.
vec3 palette(float t) {
    t = fract(t) * 8.0;
    vec3 c = mix(vec3(0.05, 0.90, 0.95), vec3(0.15, 0.42, 1.00), smoothstep(0.0, 1.0, t));
    c = mix(c, vec3(0.58, 0.25, 1.00), smoothstep(1.0, 2.0, t));
    c = mix(c, vec3(1.00, 0.20, 0.42), smoothstep(2.0, 3.0, t));
    c = mix(c, vec3(1.00, 0.62, 0.18), smoothstep(3.0, 4.0, t));
    c = mix(c, vec3(0.72, 0.95, 0.20), smoothstep(4.0, 5.0, t));
    c = mix(c, vec3(0.15, 0.95, 0.35), smoothstep(5.0, 6.0, t));
    c = mix(c, vec3(0.05, 0.95, 0.68), smoothstep(6.0, 7.0, t));
    return mix(c, vec3(0.05, 0.90, 0.95), smoothstep(7.0, 8.0, t));
}

// Coverage left of the edge a -> b. All shape coordinates are for a 32-pixel pointer
// with its hotspot at 0,0.
float edgeCover(vec2 p, vec2 a, vec2 b, float inset, float pixel) {
    vec2 along = normalize(b - a);
    vec2 inward = vec2(along.y, -along.x);
    return clamp((dot(p - a, inward) - inset) / pixel + 0.5, 0.0, 1.0);
}

float triangleCover(vec2 p, vec2 a, vec2 b, vec2 c, float inset, float pixel) {
    return edgeCover(p, a, b, inset, pixel)
        * edgeCover(p, b, c, inset, pixel)
        * edgeCover(p, c, a, inset, pixel);
}

float arrowCover(vec2 p, float inset, float pixel) {
    float head = triangleCover(p, vec2(0.0), vec2(0.0, 23.0), vec2(16.5, 16.5), inset, pixel);
    float stem = edgeCover(p, vec2(3.6, 15.0), vec2(8.0, 25.5), inset, pixel)
        * edgeCover(p, vec2(8.0, 25.5), vec2(12.6, 23.6), inset, pixel)
        * edgeCover(p, vec2(12.6, 23.6), vec2(8.2, 13.1), inset, pixel)
        * edgeCover(p, vec2(8.2, 13.1), vec2(3.6, 15.0), 0.0, pixel);
    return max(head, stem);
}

// Premultiplied pointer colour.
vec4 pointerImage(vec2 p, float pixel) {
    if (POINTER_SHAPE == 1) {
        float body = triangleCover(p, vec2(0.0, -0.6), vec2(0.0, 32.2), vec2(23.8, 23.7), 0.0, pixel)
            * edgeCover(p, vec2(20.6, 32.0), vec2(20.6, 0.0), 0.0, pixel);
        float white = triangleCover(p, vec2(1.0, 0.8), vec2(1.0, 28.2), vec2(20.5, 20.9), 0.0, pixel);
        float rim = triangleCover(p, vec2(4.0, 9.7), vec2(4.0, 24.0), vec2(14.6, 20.3), 0.0, pixel);
        float hole = triangleCover(p, vec2(5.0, 14.9), vec2(5.0, 22.5), vec2(10.7, 20.55), 0.0, pixel);
        float alpha = body * (1.0 - hole * (1.0 - FILL));
        return vec4(vec3(min(white * (1.0 - rim) + hole * FILL * 0.55, alpha)), alpha);
    }
    float outer = arrowCover(p, 0.0, pixel);
    float inner = arrowCover(p, 1.5, pixel);
    return vec4(vec3(max(outer - inner, 0.0) + inner * FILL * 0.55), outer);
}

// Grade a colour as if seen through a dirty green filter.
vec3 greenFilter(vec3 c) {
    float luma = dot(c, vec3(0.30, 0.55, 0.15));
    vec3 murky = mix(c, luma * vec3(0.62, 1.25, 0.60), 0.55) * vec3(0.72, 0.95, 0.66);
    return mix(c, murky, GREEN_FILTER * 1.2);
}

// Copies left between p1 and p2, oldest first. Positions depend only on settled samples,
// so a copy stays where it was made. p0 is the sample before p1; behind is the path
// length from p1 to the pointer.
void afterimages(vec2 here, vec4 p0, vec4 p1, vec4 p2, float unit, float pixel, bool growing, float behind, inout vec4 colour) {
    vec2 a = p1.xy * umbriel_size;
    vec2 chord = p2.xy * umbriel_size - a;
    float span = length(chord);
    if (p2.z >= LIFE || behind - span >= MAX_LENGTH || span < 1.0 || span > MAX_JUMP) {
        return;
    }
    // Samples are only taken on motion: after a rest, time the stroke from when it left p1.
    float dt = clamp(p1.z - p2.z, 0.008, 0.040);
    float gate = smoothstep(0.8, 1.2, span / dt / MIN_SPEED);
    if (gate <= 0.0) {
        return;
    }
    // Continue the circle through the three samples, so curved strokes stay curved.
    vec2 into = a - p0.xy * umbriel_size;
    vec2 bow = vec2(0.0);
    if (dot(into, into) > 1.0 && length(into) < MAX_JUMP && p0.z - p1.z < 0.060) {
        vec2 tangent = into / dot(into, into) + chord / (span * span);
        tangent /= max(length(tangent), 0.000001);
        float bend = dot(tangent, chord) / span;
        bow = (tangent * span - chord * bend) * smoothstep(0.5, 0.8, bend);
    }
    // Skip pixels no copy can reach.
    float near = clamp(dot(here - a, chord) / (span * span), 0.0, 1.0);
    if (length(here - a - chord * near) > POINTER_SIZE * 1.2 + 0.25 * length(bow)) {
        return;
    }
    // Spread copies evenly over a finished segment; the newest is still growing, so fix its gap.
    float gap = max(SPACING, span / float(COPIES));
    if (!growing) {
        gap = span / clamp(floor(span / SPACING + 0.5), 1.0, float(COPIES));
    }
    for (int i = 0; i < COPIES; ++i) {
        float s = float(i) * gap / span;
        if (i == 0 || s * span < span - 0.5 * gap) {
            float age = p2.z + dt * (1.0 - s);
            float left = 1.0 - smoothstep(HOLD, 1.0, age / LIFE);
            left *= 1.0 - smoothstep(0.65, 1.0, (behind - s * span) / MAX_LENGTH);
            if (left > 0.0) {
                vec2 at = a + chord * s + bow * s * (1.0 - s);
                vec4 copy = pointerImage((here - at) * unit, pixel);
                float light = copy.r / max(copy.a, 0.001);
                vec3 tint = greenFilter(palette((p2.w - dt * (1.0 - s) + 60.0) / COLOUR_CYCLE));
                // Light parts take the colour, outlines a deep shade of it.
                vec3 ink = mix(tint * 0.20, mix(tint, vec3(1.0), 0.06), light);
                float alpha = copy.a * left * gate * OPACITY;
                colour = vec4(ink * alpha, alpha) + colour * (1.0 - alpha);
            }
        }
    }
}

vec4 cursor(vec2 uv) {
    vec4 source = umbriel_sample(uv);
    if (umbriel_pointer_count < 2) {
        return source;
    }
    vec2 here = uv * umbriel_size;
    float unit = 32.0 / POINTER_SIZE;
    float pixel = unit / max(umbriel_scale, 0.01);
    // Path length still ahead of the sample being drawn.
    float behind = 0.0;
    vec4 last = umbriel_pointer_path[0];
    for (int k = 1; k < 64; ++k) {
        if (k < umbriel_pointer_count) {
            behind += length((umbriel_pointer_path[k].xy - last.xy) * umbriel_size);
            last = umbriel_pointer_path[k];
        }
    }
    vec4 images = vec4(0.0);
    vec4 p0 = vec4(0.0);
    vec4 p1 = p0;
    vec4 p2 = p0;
    for (int k = 0; k < 64; ++k) {
        if (k < umbriel_pointer_count) {
            vec4 next = umbriel_pointer_path[k];
            p0 = k == 0 ? next : p1;
            p1 = k == 0 ? next : p2;
            p2 = next;
            if (k > 0) {
                afterimages(here, p0, p1, p2, unit, pixel, k == umbriel_pointer_count - 1, behind, images);
                behind -= length((p2.xy - p1.xy) * umbriel_size);
            }
        }
    }
    return vec4(images.rgb * source.a + source.rgb * (1.0 - images.a), source.a);
}
