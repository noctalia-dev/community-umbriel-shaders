// ============================================================================
// Senbonzakura Kageyoshi — V5.4.2 Sakura Blade Details (corrected experiment)
// Umbriel window animation | Preset: senbonzakura
//
// A fan-made procedural transition inspired by Byakuya Kuchiki's Senbonzakura
// Kageyoshi from BLEACH. A flowing storm of luminous sakura petals sweeps
// across the window: it reveals the content on open and disperses on close.
//
// Visuals : stylized sakura petals, richer pearl-white reflections, pink/magenta tones,
//           individual highlights, subtle sparkles and adaptive particle density.
// Tech    : GLSL ES 1.00 fragment shader using Umbriel's animation preset API.
// Entry   : vec4 animation(vec2 uv)
//
// Unofficial fan-made effect. Not affiliated with BLEACH or its rights holders.
// ============================================================================

const float SK_PI = 3.14159265359;

float sk_hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

vec2 sk_rotate(vec2 p, float a) {
    float c = cos(a);
    float s = sin(a);
    return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

// Pointed sakura-blade silhouette with a subtle curved centre line.
float sk_petal_sdf(vec2 p, float bend) {
    float x = clamp(p.x, -1.0, 1.0);
    float taper = sqrt(max(0.0, 1.0 - x * x));
    float width = (0.245 + 0.055 * x) * taper;
    float centreLine = bend * (x * x - 0.25);
    float body = abs(p.y - centreLine) - width;
    float tips = abs(p.x) - 1.0;
    return max(body, tips);
}

vec4 sk_sakura_storm(vec2 uv, float progress, float aspect, float energy) {
    // Both directions use the same local flow space. This preserves the V4
    // close motion while mirroring the stream for the opening animation.
    vec2 flowUV = vec2(umbriel_direction > 0.0 ? uv.x : 1.0 - uv.x, uv.y);

    // Keep the same 9x7 neighborhood (63 candidates per fragment) as V5.1.
    // Increase the underlying cell population with target dimensions, so large
    // windows receive proportionally more petals without adding loop iterations.
    // Smaller windows keep the original V5.1 grid unchanged.
    vec2 targetScale = clamp(umbriel_size / vec2(900.0, 700.0),
                             vec2(1.0), vec2(1.55));
    vec2 grid = vec2(40.0, 34.0) * targetScale;
    // Scale advection in inverse proportion to cell density. This keeps the
    // same neighborhood search valid when large windows use a denser grid.
    vec2 motionScale = 1.0 / targetScale;

    // Intermediate size compromise: slightly smaller than V5.3 (0.78),
    // while staying visibly larger than V5.2 (0.64) on tall windows.
    // This changes only petal scale; density, motion, lighting and culling stay intact.
    float petalSizeScale = clamp(820.0 / max(umbriel_size.y, 820.0), 0.72, 1.0);
    vec2 baseCell = floor(flowUV * grid);
    vec3 colourAccum = vec3(0.0);
    float alphaAccum = 0.0;

    for (int y = -3; y <= 3; y++) {
        for (int x = -7; x <= 1; x++) {
            vec2 cell = baseCell + vec2(float(x), float(y));
            float seed = sk_hash21(cell
                + umbriel_random_seed.xy * 91.7
                + umbriel_random_seed.zw * 17.3);

            float r1 = fract(seed * 127.1 + umbriel_random_seed.x * 13.7);
            float r2 = fract(seed * 311.7 + umbriel_random_seed.y * 19.1);
            float r3 = fract(seed * 74.7  + umbriel_random_seed.z * 23.3);
            float r4 = fract(seed * 269.5 + umbriel_random_seed.w * 29.9);
            float r5 = fract(seed * 53.1  + umbriel_random_seed.z * 7.7);
            float r6 = fract(seed * 181.3 + umbriel_random_seed.x * 31.1);
            float r7 = fract(seed * 419.3 + umbriel_random_seed.y * 11.9);

            // Independent X/Y jitter breaks the visual grid and lets the petals
            // spread beyond the thin vertical ribbon seen in V4.
            float jitterX = (r1 - 0.5) * 0.72;
            float jitterY = (r2 - 0.5) * 1.04;
            float homeX = (cell.x + 0.5 + jitterX) / grid.x;
            float homeY = (cell.y + 0.5 + jitterY) / grid.y;

            // Longer, varied lifetimes let old petals drift into the wake.
            float birth = homeX * 0.95 - 0.025 + (r3 - 0.5) * 0.060;
            float age = progress - birth;
            float life = 0.48 + 0.23 * r4;

            // A large share of the 63 neighboring cells are not alive at this
            // transition phase. Skip all movement and shading work for them.
            if (age > 0.0 && age < life && energy > 0.001) {
                float safeAge = age;
                float phase = r1 * SK_PI * 2.0 + r3 * 6.28318;
                float speed = 0.095 + 0.105 * r5;

                float depth = mix(0.58, 1.12, r6);
                float petalLength = mix(0.0065, 0.0170, r5) * depth * petalSizeScale;
                // A restrained shape variation: most petals keep the exact Pearl Sheen profile.
                float sakuraShapeVariant = step(0.88, r7);
                float widthScale = mix(0.42, 0.52, r7)
                                 * (1.0 + 0.06 * sakuraShapeVariant);
                float verticalDrift = (r2 - 0.5) * safeAge * 0.18;

                // Conservative motion envelope. It accounts for the maximum
                // cross-current, orbit, flutter, tail and petal length. Most
                // candidate cells fail this cheap test and avoid trig/SDF work.
                float predictedX = homeX + safeAge * speed * motionScale.x;
                float predictedY = homeY + verticalDrift * motionScale.y;
                float coarseX = (0.014 + 0.022 * safeAge) * motionScale.x
                              + (2.50 * petalLength / max(aspect, 0.55)) + 0.002;
                float coarseY = (0.035 + 0.038 * safeAge) * motionScale.y
                              + 2.50 * petalLength + 0.002;
                vec2 coarseDelta = abs(flowUV - vec2(predictedX, predictedY));

                if (coarseDelta.x < coarseX && coarseDelta.y < coarseY) {
                    float fadeIn = smoothstep(0.0, 0.040, age);
                    float fadeOut = 1.0 - smoothstep(life - 0.11, life, age);
                    float alive = fadeIn * fadeOut * energy;

                    float swirlRate = 4.2 + r6 * 5.8;
                    float swirlPhase = phase + safeAge * swirlRate;
                    float crossCurrent = sin(homeY * 18.0 + progress * 7.0 + phase) * 0.014;
                    float orbitX = cos(swirlPhase) * (0.010 + 0.012 * r7) * safeAge;
                    float orbitY = sin(swirlPhase) * (0.018 + 0.020 * r7) * safeAge;

                    float flutter = sin(age * (10.0 + r4 * 9.0) + phase);
                    float broadWave = sin(age * 6.8 + phase * 1.7 + homeX * 9.0);
                    float petalX = homeX
                                 + (safeAge * speed + crossCurrent + orbitX) * motionScale.x;
                    float petalY = homeY
                                 + (flutter * (0.009 + 0.014 * r2)
                                 + broadWave * 0.012
                                 + orbitY + verticalDrift) * motionScale.y;

                    float angle = (r3 - 0.5) * 2.55
                                + sin(age * (8.0 + r6 * 8.0) + phase) * 0.66
                                + broadWave * 0.30;

                    // Rotation and the detailed petal SDF are only evaluated
                    // when this fragment is near the possible petal footprint.
                    vec2 localDelta = (flowUV - vec2(petalX, petalY)) * vec2(aspect, 1.0);
                    float footprintRadius = petalLength * 2.50 + 0.0015;
                    if (dot(localDelta, localDelta) < footprintRadius * footprintRadius) {
                        vec2 q = sk_rotate(localDelta, -angle)
                               / vec2(petalLength, petalLength * widthScale);

                        // Slightly fuller curve on selected petals; no change to the petal SDF.
                        float bend = (r2 - 0.5) * mix(0.42, 0.46, sakuraShapeVariant);
                        float d = sk_petal_sdf(q, bend);
                        float body = 1.0 - smoothstep(-0.060, 0.085, d);
                        float rim = 1.0 - smoothstep(0.010, 0.145, abs(d));
                        float curve = bend * (q.x * q.x - 0.25);
                        float centreDistance = abs(q.y - curve);

                        // Individual luminous vein, reflective edge and soft halo.
                        float centreSheen = 1.0 - smoothstep(0.010, 0.185, centreDistance);
                        float vein = centreSheen
                                   * (1.0 - smoothstep(0.38, 0.96, abs(q.x))) * body;
                        float edgeSide = mix(0.18, -0.18, step(0.5, r4));
                        float edgeGlint = (1.0 - smoothstep(0.010, 0.145,
                                                           abs((q.y - curve) - edgeSide)))
                                        * (1.0 - smoothstep(0.55, 0.98, abs(q.x))) * body;
                        float tail = (1.0 - smoothstep(0.025, 0.205, centreDistance))
                                   * smoothstep(-2.35, -1.40, q.x)
                                   * (1.0 - smoothstep(-1.15, -0.30, q.x))
                                   * (0.045 + 0.055 * r7);

                        vec3 pinkDeep = vec3(0.88, 0.075, 0.37);
                        vec3 pinkMain = vec3(1.00, 0.30, 0.62);
                        vec3 pinkPale = vec3(1.00, 0.96, 1.00);
                        vec3 petalColour = mix(pinkDeep, pinkMain, 0.25 + 0.75 * r2);
                        float petalLight = clamp(vein * 1.12 + rim * 0.19 + edgeGlint * 0.82,
                                                 0.0, 1.0);

                        // Occasional individual sparkles: only a small, stable
                        // subset of petals receives a tiny glint. The pulse is
                        // phase-shifted per petal, so highlights never flash in sync.
                        // This is evaluated only inside an actual petal footprint.
                        float sparkle = 0.0;
                        if (r5 > 0.78 && body > 0.15) {
                            // A triangle-like pulse uses fract/smoothstep instead
                            // of another trig call, keeping the shimmer inexpensive.
                            float sparkleCycle = fract(progress * 2.2 + phase * 0.11 + r6);
                            float sparklePulse = 1.0 - smoothstep(
                                0.10, 0.24, abs(sparkleCycle - 0.5));
                            vec2 sparklePoint = vec2(mix(-0.62, 0.62, r6),
                                                     curve + (r7 - 0.5) * 0.10);
                            vec2 sparkleDelta = q - sparklePoint;
                            float sparkleDistance2 = dot(sparkleDelta, sparkleDelta);
                            float sparkleCore = 1.0 - smoothstep(0.000324, 0.005625,
                                                                 sparkleDistance2);
                            float sparkleHalo = 1.0 - smoothstep(0.0016, 0.0484,
                                                                 sparkleDistance2);
                            sparkle = sparklePulse
                                    * (sparkleCore * 0.82 + sparkleHalo * 0.18)
                                    * body;
                        }

                        petalColour = mix(petalColour, pinkPale,
                                          clamp(petalLight + sparkle, 0.0, 1.0));

                        float localGlow = (1.0 - smoothstep(0.0, 0.24, max(d, 0.0)))
                                        * (1.0 - body) * 0.15;
                        float depthOpacity = mix(0.48, 0.96, r6);
                        float alpha = clamp((body * 0.82 + tail + rim * 0.055 + localGlow)
                                            * alive * depthOpacity, 0.0, 0.92);

                        // Premultiplied front-to-back accumulation.
                        colourAccum = petalColour * alpha
                                    + colourAccum * (1.0 - alpha);
                        alphaAccum = alpha + alphaAccum * (1.0 - alpha);
                    }
                }
            }
        }
    }

    return vec4(colourAccum, alphaAccum);
}

vec4 animation(vec2 uv) {
    float progress = clamp(umbriel_clamped_progress, 0.0, 1.0);
    float opening = umbriel_direction > 0.0 ? 1.0 : 0.0;
    float aspect = clamp(umbriel_size.x / max(umbriel_size.y, 1.0), 0.55, 2.4);
    float flowX = opening > 0.5 ? uv.x : 1.0 - uv.x;

    // Keep the same lateral reveal as V4, with a slightly livelier edge.
    float row = floor(uv.y * 30.0);
    float rowNoise = sk_hash21(vec2(row, umbriel_random_seed.x * 173.0));
    float wobble = sin(uv.y * 16.0 + umbriel_random_seed.y * SK_PI * 2.0) * 0.020
                 + sin(uv.y * 34.0 - umbriel_random_seed.z * SK_PI * 2.0) * 0.012
                 + sin(uv.y * 59.0 + umbriel_random_seed.w * SK_PI) * 0.005
                 + (rowNoise - 0.5) * 0.020;

    float front = mix(-0.105, 1.105, progress) + wobble;
    float feather = 0.016 + 0.007 * sin(uv.y * 25.0 + progress * SK_PI);
    float sweptRegion = 1.0 - smoothstep(front - feather, front + feather, flowX);
    float visibility = opening > 0.5 ? sweptRegion : 1.0 - sweptRegion;

    // V4 fade timing is retained, so the closure's ending remains familiar.
    float energy = smoothstep(0.0, 0.045, progress)
                 * (1.0 - smoothstep(0.94, 1.0, progress));

    vec4 source = umbriel_sample(uv);
    vec4 petals = vec4(0.0);
    if (energy > 0.001) {
        petals = sk_sakura_storm(uv, progress, aspect, energy);
    }

    // Layered sakura light: a broad rose haze, a bright pink core, and a very
    // thin pale highlight. The light tracks the irregular reveal front.
    float frontDist = abs(flowX - front);
    float halo = exp(-frontDist * 13.0) * energy * 0.105;
    float core = exp(-frontDist * 39.0) * energy * 0.18;
    float highlight = exp(-frontDist * 92.0) * energy * 0.10;
    float lightAlpha = clamp(halo + core + highlight, 0.0, 0.34);

    vec3 roseLight = vec3(1.00, 0.24, 0.58);
    vec3 whitePink = vec3(1.00, 0.78, 0.91);
    vec3 lightColour = mix(roseLight, whitePink, clamp(highlight / 0.10, 0.0, 1.0));

    float magicAlpha = lightAlpha + petals.a * (1.0 - lightAlpha);
    vec3 magicRgb = lightColour * lightAlpha
                  + petals.rgb * (1.0 - lightAlpha);

    // Umbriel expects premultiplied RGBA output.
    float sourceAlpha = source.a * visibility;
    vec3 sourceRgb = source.rgb * visibility;
    float outAlpha = magicAlpha + sourceAlpha * (1.0 - magicAlpha);
    vec3 outRgb = magicRgb + sourceRgb * (1.0 - magicAlpha);
    return vec4(outRgb, outAlpha);
}
