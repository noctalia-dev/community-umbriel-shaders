// SPDX-License-Identifier: MIT
// Copyright (c) 2026 SKAND9337
// Thin crimson thread that forms just behind the pointer, then thins and fades.
// Path traversal adapted from Umbriel's bundled trail-path (Noctalia, MIT).

// Timing, in seconds since the pointer passed a point.
const float FADE_IN_START = 0.033;     // Nothing is drawn closer to the pointer than this; 0 removes the lag.
const float FADE_IN_END = 0.117;       // Full strength from here.
const float HOLD_END = 0.138;          // Starts thinning and fading here.
const float LIFE = 0.600;              // Gone by here; stay below the two-second path retention.

// Shape, in logical pixels.
const float WIDTH = 6.7;               // Thickest part of the stroke.
const float MAX_LENGTH = 700.0; // Longest trail along the path; its last part thins and fades.
const float WIDTH_TAIL = 1.8; 		   // Thickness as it disappears.

// Colour. Red is added to what is underneath, up to LEVEL; green and blue pass through.
const float STRENGTH = 0.93;           // 0..1, peak opacity.
const float LEVEL = 0.79;    	 	   // Brightest red the thread reaches, 0..1.
const float FADE_CURVE = 2.0;		   // 1 = linear fade; higher drops off sooner.
const float LIGHT_COVER = 0.6;		   // Adding red to white is invisible, so cover light areas instead; 0 = pure add.

const float MAX_JUMP = 2000.0; // Longer gaps between samples are treated as pointer warps.
const int PIECES = 6;

// Intensity left at distance d from a point of the given age, with `behind` logical pixels
// of path between it and the pointer.
float threadCoverage(float d, float age, float behind) {
    if (age <= FADE_IN_START || age >= LIFE || behind >= MAX_LENGTH) {
        return 0.0;
    }
    float grow = smoothstep(FADE_IN_START, FADE_IN_END, age);
    float left = 1.0 - clamp((age - HOLD_END) / (LIFE - HOLD_END), 0.0, 1.0);
    left = min(left, 1.0 - smoothstep(0.6, 1.0, behind / MAX_LENGTH));
    float width = mix(WIDTH_TAIL, WIDTH, min(left, grow));
    float scale = max(umbriel_scale, 0.01);
    float edge = clamp((0.5 * width - d) * scale + 0.5, 0.0, min(1.0, width * scale));
    return edge * grow * pow(left, FADE_CURVE) * STRENGTH;
}

// Tangent where the path bends from `into` to `out_`, sized for the curve along `chord`.
// Uses the circle through the three samples, so fast loops stay round between sparse
// samples; sharp turns lose their tangent and stay sharp.
vec2 arcTangent(vec2 into, vec2 out_, vec2 chord, float span) {
    vec2 direction = into / (dot(into, into) + 4.0) + out_ / (dot(out_, out_) + 4.0);
    direction /= max(length(direction), 0.000001);
    float bend = dot(direction, chord) / span;
    return direction * span * 2.0 / (1.0 + max(bend, 0.0)) * smoothstep(0.1, 0.6, bend);
}

// Curve from p1 to p2; p0 and p3 are its neighbours (repeated at the ends).
// Rising coverage is added once per pass, so joints stay even and crossings build up.
void threadSegment(vec2 here, vec4 p0, vec4 p1, vec4 p2, vec4 p3, float behind, inout float total, inout float last) {
    vec2 a = p1.xy * umbriel_size;
    vec2 b = p2.xy * umbriel_size;
    vec2 chord = b - a;
    float span = length(chord);
    if (p2.z >= LIFE || behind - span >= MAX_LENGTH || p1.z <= FADE_IN_START || span < 0.05 || span > MAX_JUMP) {
        last = 0.0;
        return;
    }
    vec2 before = a - p0.xy * umbriel_size;
    vec2 after = p3.xy * umbriel_size - b;
    before *= step(length(before), MAX_JUMP);
    after *= step(length(after), MAX_JUMP);
    vec2 m0 = arcTangent(before, chord, chord, span);
    vec2 m1 = arcTangent(chord, after, chord, span);
    float bulge = (4.0 / 27.0) * (length(m0 - chord) + length(m1 - chord));
    float t = clamp(dot(here - a, chord) / (span * span), 0.0, 1.0);
    if (length(here - a - chord * t) > bulge + WIDTH + 1.0) {
        last = 0.0;
        return;
    }
    // Samples are only taken on motion: after a rest, age the stroke from when it left p1.
    float ageStart = min(p1.z, p2.z + 0.040);
    vec2 previous = a;
    for (int j = 1; j <= PIECES; ++j) {
        float s = float(j) / float(PIECES);
        float s2 = s * s;
        float s3 = s2 * s;
        vec2 point = (2.0 * s3 - 3.0 * s2 + 1.0) * a + (s3 - 2.0 * s2 + s) * m0
            + (3.0 * s2 - 2.0 * s3) * b + (s3 - s2) * m1;
        vec2 piece = point - previous;
        vec2 rel = here - previous;
        float u = clamp(dot(rel, piece) / max(dot(piece, piece), 0.0001), 0.0, 1.0);
        float along = (float(j) - 1.0 + u) / float(PIECES);
        float age = mix(ageStart, p2.z, along);
        float now = threadCoverage(length(rel - piece * u), age, behind - span * along);
        total += max(0.0, now - last);
        last = now;
        previous = point;
    }
}

vec4 cursor(vec2 uv) {
    vec4 source = umbriel_sample(uv);
    if (umbriel_pointer_count < 2) {
        return source;
    }
    vec2 here = uv * umbriel_size;
    // Path length between the segment being drawn and the pointer.
    float behind = 0.0;
    vec4 newer = umbriel_pointer_path[0];
    for (int k = 1; k < 64; ++k) {
        if (k < umbriel_pointer_count) {
            behind += length((umbriel_pointer_path[k].xy - newer.xy) * umbriel_size);
            newer = umbriel_pointer_path[k];
        }
    }
    float total = 0.0;
    float last = 0.0;
    // Sliding window over the samples, oldest first: p0..p3 = samples k-3..k.
    vec4 p0 = vec4(0.0);
    vec4 p1 = p0;
    vec4 p2 = p0;
    vec4 p3 = p0;
    for (int k = 0; k < 64; ++k) {
        if (k < umbriel_pointer_count) {
            vec4 next = umbriel_pointer_path[k];
            if (k == 0) {
                p1 = next;
                p2 = next;
                p3 = next;
            }
            p0 = p1;
            p1 = p2;
            p2 = p3;
            p3 = next;
            if (k >= 2) {
                threadSegment(here, p0, p1, p2, p3, behind, total, last);
                behind -= length((p2.xy - p1.xy) * umbriel_size);
            }
        }
    }
    threadSegment(here, p1, p2, p3, p3, behind, total, last);
    float amount = clamp(total, 0.0, 1.0);
    if (amount <= 0.0) {
        return source;
    }
    float level = LEVEL * source.a;
    vec3 colour = source.rgb;
    colour.r = max(colour.r, min(colour.r + level * amount, level));
    float cover = amount * LIGHT_COVER * smoothstep(0.55, 0.90, source.r);
    colour = mix(colour, vec3(level, 0.0, 0.0), cover);
    return vec4(colour, source.a);
}
