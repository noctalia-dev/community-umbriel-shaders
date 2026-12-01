// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus. Original shader.
// Uses Umbriel's stable pointer birth phase to keep each crystal attached to
// its emission point. No feedback texture or continuous idle clock is needed.
const float TRAIL_LIFE = 1.65; // Seconds; stay below the two-second path retention.
const float FLAKE_SIZE = 6.5; // Maximum arm length in logical pixels; useful range 4..9.
const float FALL_SPEED = 16.0; // Logical pixels per second; useful range 0..20.
const float DENSITY = 0.55; // Fraction of motion samples emitting a particle, 0..1.
const float INTENSITY = 0.9; // 0..1.
const float TAU = 6.28318530718;

float snow_hash(float p) {
    return fract(sin(p*127.1+311.7)*43758.5453);
}
float snow_segment(vec2 p, vec2 a, vec2 b) {
    vec2 ab = b-a;
    float t = clamp(dot(p-a,ab)/max(dot(ab,ab),0.0001),0.0,1.0);
    return length(p-a-t*ab);
}
float snow_crystal(vec2 q, float size, float turn) {
    float radius = length(q);
    // Fold onto one of six arms, then mirror the two sides of that arm.
    float angle = mod((radius > 0.0 ? atan(q.y,q.x) : 0.0)-turn+TAU/12.0,TAU/6.0)-TAU/12.0;
    vec2 p = vec2(cos(angle),abs(sin(angle)))*radius;
    float d = snow_segment(p,vec2(0.0),vec2(size,0.0));
    d = min(d,snow_segment(p,vec2(size*0.45,0.0),vec2(size*0.69,size*0.24)));
    d = min(d,snow_segment(p,vec2(size*0.73,0.0),vec2(size*0.91,size*0.18)));
    return d;
}
vec4 cursor(vec2 uv) {
    vec4 source = umbriel_sample(uv);
    if (umbriel_pointer_count < 3) return source;
    vec2 here = uv*umbriel_size;
    float ice = 0.0, shadow = 0.0, gold = 0.0;
    float aa = 0.65/max(umbriel_scale,0.01);
    vec4 previous = vec4(0.0);
    for (int k = 0; k < 64; ++k) {
        if (k < umbriel_pointer_count) {
            vec4 samplePoint = umbriel_pointer_path[k];
            // The newest sample still moves; only emit from settled samples.
            if (k > 0 && k < umbriel_pointer_count-1) {
                vec2 chord = (samplePoint.xy-previous.xy)*umbriel_size;
                float travel = length(chord);
                float age = samplePoint.z;
                float seed = snow_hash(samplePoint.w+0.137);
                // Skip stationary points, long jumps, expired and sparse samples.
                if (travel >= 1.0 && travel <= 180.0 && age < TRAIL_LIFE
                        && seed < clamp(DENSITY,0.0,1.0)) {
                    float r = snow_hash(samplePoint.w+19.71);
                    float s = snow_hash(samplePoint.w+43.29);
                    float life = smoothstep(0.035,0.14,age)
                        * (1.0-smoothstep(0.65,TRAIL_LIFE,age));
                    vec2 drift = vec2((r-0.5)*age*18.0
                        + sin(age*2.2+s*TAU)*age*3.0,
                        age*FALL_SPEED*(0.7+0.3*r));
                    vec2 q = here-samplePoint.xy*umbriel_size-drift;
                    float size = FLAKE_SIZE*(0.65+0.35*r);
                    if (dot(q,q)<(size+4.0)*(size+4.0)) {
                        if (s < 0.22) {
                            // Occasional warm gold pinpricks among the ice.
                            float rays = exp(-abs(q.x)*2.0-abs(q.y)*0.6)
                                + exp(-abs(q.y)*2.0-abs(q.x)*0.6);
                            gold = max(gold,clamp(rays,0.0,1.0)*life*0.85);
                        } else {
                            float turn = r*TAU+age*(s-0.5)*1.2;
                            float d = snow_crystal(q,size,turn);
                            ice = max(ice,(1.0-smoothstep(0.32,0.32+aa,d))*life);
                            shadow = max(shadow,(1.0-smoothstep(0.6,1.25+aa,d))*life*0.5);
                        }
                    }
                }
            }
            previous = samplePoint;
        }
    }
    float tip = smoothstep(4.0,12.0,length((uv-umbriel_pointer)*umbriel_size));
    float strength = clamp(INTENSITY,0.0,1.0)*tip;
    vec3 colour = mix(source.rgb,vec3(0.16,0.30,0.42)*source.a,shadow*strength);
    colour = mix(colour,vec3(0.82,0.94,1.0)*source.a,ice*strength);
    colour = mix(colour,vec3(1.0,0.77,0.32)*source.a,gold*strength);
    return vec4(colour,source.a);
}
