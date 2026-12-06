// ============================================================================
// Senbonzakura Kurohana Step Reveal — S5.9.7 Sakura Density Balance
//
// A full-scene workspace transition inspired by Byakuya Kuchiki's Senbonzakura
// Kageyoshi from BLEACH. A dense Pearl Sheen petal storm travels downward in sync with the
// workspace reveal. The petal current, irregular reveal front and luminous
// sakura edge share one timeline, then fade together at the transition end.
//
// Visuals: Pearl Sheen petals, pink/white reflections, individual sparkles,
//          full-screen density, Pearl Sheen lighting, Sakura Shape variation,
//          vivid rose light attached directly to each diagonal cut edge.
// Variant: S5.9.7 trims independent petal trajectories by about 13.5%, with a subtle size compensation. S5.9.6 remains the runtime base.
// Approved fallback: S5.9.1 Clean Handoff.
// Rendering: GLSL ES 1.00 full-scene workspace reveal using Umbriel's incoming
//            workspace sampling API. The approved Pearl Sheen petal generator
//            and corrected Sakura Shape variation are reused.
//
// Preset: senbonzakura-workspace
// Required workspace setting: animation.workspaces.style = "reveal"
// ============================================================================

const float SK_PI = 3.14159265359;

float sk_hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}


float sk_value_noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = sk_hash21(i);
    float b = sk_hash21(i + vec2(1.0, 0.0));
    float c = sk_hash21(i + vec2(0.0, 1.0));
    float d = sk_hash21(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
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
    // The seed field covers the complete output throughout the transition.
    // A slightly moderated 1.28-screen travel lets each petal read clearly
    // while preserving the continuous, rain-like downward current.
    // uv.x is the inverted screen-Y axis after the 90-degree UV rotation.
    float collectiveDrift = progress * 1.28;
    vec2 flowUV = vec2(uv.x + collectiveDrift, uv.y);

    // Slightly lower the number of independent petal trajectories while keeping
    // the overall field visually full. The 9x7 candidate search remains fixed.
    vec2 orientedSize = vec2(umbriel_size.y, umbriel_size.x);
    vec2 targetScale = clamp(orientedSize / vec2(900.0, 700.0),
                             vec2(1.0), vec2(1.55));
    vec2 grid = vec2(43.0, 37.0) * targetScale;
    float petalSizeScale = clamp(820.0 / max(umbriel_size.y, 820.0), 0.72, 1.0)
                         * (umbriel_size.y / max(umbriel_size.x, 1.0));

    vec2 baseCell = floor(flowUV * grid);
    vec3 colourAccum = vec3(0.0);
    float alphaAccum = 0.0;

    // Symmetric 9x7 neighbourhood: the same fixed 63 candidates are evaluated
    // at every progress value, so the cloud does not thin out near the end.
    for (int y = -3; y <= 3; y++) {
        for (int x = -4; x <= 4; x++) {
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

            float jitterX = (r1 - 0.5) * 0.72;
            float jitterY = (r2 - 0.5) * 1.16;
            float homeX = (cell.x + 0.5 + jitterX) / grid.x;
            float homeY = (cell.y + 0.5 + jitterY) / grid.y;
            float depth = mix(0.58, 1.12, r6);
            float petalLength = mix(0.0065, 0.0170, r5) * depth * petalSizeScale * 1.05;
            // Petal length is compensated by +5% for lower seed density;
            // this keeps the field visually full while reducing independent motion.
            // Exact subtle shape split from the approved Sakura Shape Experiment:
            // 88% keep the Pearl Sheen profile; 12% are slightly fuller/curved.
            float sakuraShapeVariant = step(0.88, r7);
            float widthScale = mix(0.42, 0.52, r7)
                             * (1.0 + 0.06 * sakuraShapeVariant);

            // Conservative pre-cull derived from the exact bounds of the
            // existing movement and circular footprint test. This is tighter
            // than the old loose margin, but cannot reject a petal that could
            // pass the later footprint test.
            vec2 seedDelta = abs(flowUV - vec2(homeX, homeY));
            float footprintRadius = petalLength * 2.50 + 0.0015;
            // Small numeric headroom is included beyond the analytical maxima.
            float maxMotionX = 0.0325;
            float maxMotionY = 0.0445;
            float preCullX = maxMotionX + footprintRadius / max(aspect, 0.0001);
            float preCullY = maxMotionY + footprintRadius;
            if (seedDelta.x < preCullX && seedDelta.y < preCullY) {
                float phase = r1 * SK_PI * 2.0 + r3 * 6.28318;
                float flowTime = clamp(progress * 0.90 + (r3 - 0.5) * 0.08, 0.0, 1.0);
                float localWave = sin(flowTime * 6.28318 * (0.65 + r4 * 0.35) + phase)
                                * (0.006 + 0.010 * r7);
                float crossCurrent = sin(homeY * 18.0 + flowTime * 7.0 + phase) * 0.014;
                float orbitX = cos(phase + flowTime * (4.2 + r6 * 5.8))
                             * (0.004 + 0.008 * r7);
                float flutter = sin(flowTime * (10.0 + r4 * 9.0) + phase);
                float broadWave = sin(flowTime * 6.8 + phase * 1.7 + homeX * 9.0);

                // Global downward drift is shared by every petal. Small local
                // currents and flutter keep the field organic without thinning it.
                float petalX = homeX + localWave + crossCurrent * 0.28 + orbitX;
                float petalY = homeY
                              + flutter * (0.009 + 0.014 * r2)
                              + broadWave * 0.012
                              + (r2 - 0.5) * flowTime * 0.018;
                float angle = (r3 - 0.5) * 2.55
                            + sin(flowTime * (8.0 + r6 * 8.0) + phase) * 0.66
                            + broadWave * 0.30;

                vec2 localDelta = (flowUV - vec2(petalX, petalY)) * vec2(aspect, 1.0);
                if (dot(localDelta, localDelta) < footprintRadius * footprintRadius) {
                    vec2 q = sk_rotate(localDelta, -angle)
                           / vec2(petalLength, petalLength * widthScale);

                    // Exact Pearl Sheen petal shading and corrected Sakura shape.
                    float bend = (r2 - 0.5) * mix(0.42, 0.46, sakuraShapeVariant);
                    float d = sk_petal_sdf(q, bend);
                    float body = 1.0 - smoothstep(-0.060, 0.085, d);
                    float rim = 1.0 - smoothstep(0.010, 0.145, abs(d));
                    float curve = bend * (q.x * q.x - 0.25);
                    float centreDistance = abs(q.y - curve);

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

                    float sparkle = 0.0;
                    if (r5 > 0.78 && body > 0.15) {
                        float sparkleCycle = fract(progress * 1.98 + phase * 0.11 + r6);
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
                                        * energy * depthOpacity, 0.0, 0.92);

                    // Premultiplied front-to-back accumulation.
                    colourAccum = petalColour * alpha
                                + colourAccum * (1.0 - alpha);
                    alphaAccum = alpha + alphaAccum * (1.0 - alpha);
                }
            }
        }
    }

    return vec4(colourAccum, alphaAccum);
}

// ---------------------------------------------------------------------------
// Kurohana step-reveal cuts.
// A dark frame gradually takes over the outgoing workspace. Diagonal ink cuts
// then open at staggered times, revealing the incoming workspace through each
// slit. A thin Sakura rim traces the cut; there is no global wave or flash.
vec3 sk_ink_cut(vec2 uv, float progress, vec4 seed,
                vec2 origin, vec2 tangent, float halfLength,
                float maxWidth, float delay, float id) {
    float aspect = umbriel_size.x / max(umbriel_size.y, 1.0);
    vec2 p = (uv - 0.5) * vec2(aspect, 1.0);
    vec2 normal = vec2(-tangent.y, tangent.x);
    vec2 rel = p - origin;
    float along = dot(rel, tangent);
    float across = dot(rel, normal);

    float localTime = clamp((progress - delay) / 0.77, 0.0, 1.0);
    float draw = smoothstep(0.02, 0.82, localTime);
    float open = smoothstep(0.30, 0.92, localTime);
    float currentLength = mix(0.035, halfLength, draw);
    float ends = 1.0 - smoothstep(currentLength - 0.085,
                                  currentLength + 0.055, abs(along));

    // Conservative bound: maximum width (maxWidth*1.12), maximum bend (0.018)
    // and outer Sakura bloom radius (0.020). Outside this band, reveal, core
    // and bloom are all exactly zero, so skip the per-cut hash and bend sine.
    float maxVisibleAcross = maxWidth * 1.12 + 0.0385;
    if (abs(across) > maxVisibleAcross) {
        return vec3(0.0);
    }

    float h = sk_hash21(vec2(id * 17.3 + seed.x * 31.0,
                             seed.y * 53.0 + seed.z * 11.0 + id));
    float width = mix(0.0018, maxWidth * mix(0.82, 1.12, h),
                      smoothstep(0.06, 0.78, localTime));

    // Keep the original irregular cut path and geometry exactly unchanged.
    float bend = sin(along * (7.0 + h * 3.0) + seed.w * 9.0 + id) * 0.009
               + (h - 0.5) * 0.018;
    float dist = abs(across - bend);
    float cut = (1.0 - smoothstep(width, width + 0.009, dist)) * ends;
    float reveal = cut * open;

    // Rose light is centred ON the geometric cut boundary (dist == width).
    // There is no separate inner pearl stripe: that made the edge read as
    // a second layer sitting behind the actual slit.
    float boundaryDistance = abs(dist - width);
    float roseCore = 1.0 - smoothstep(0.0009, 0.0040, boundaryDistance);
    float roseBloom = 1.0 - smoothstep(0.0028, 0.020, boundaryDistance);
    float edgeActivation = smoothstep(0.05, 0.22, localTime)
                         * (1.0 - open * 0.12);
    float edgeMask = ends * edgeActivation;
    float core = roseCore * edgeMask;
    float bloom = roseBloom * edgeMask;

    return vec3(clamp(reveal, 0.0, 1.0),
                clamp(core, 0.0, 1.0),
                clamp(bloom, 0.0, 1.0));
}

vec3 sk_kurohana_step_field(vec2 uv, float progress, vec4 seed) {
    // Each slash is evaluated only after its stagger delay. The progress value
    // is uniform for the whole draw, so these branches are coherent across the
    // screen and avoid calculating unopened cut geometry.
    vec3 result = vec3(0.0);

    if (progress > 0.035) {
        result = max(result, sk_ink_cut(uv,progress,seed,
            vec2(-0.10,-0.10),vec2(0.7899922315,-0.6131168520),1.12,0.040,0.035,1.0));
    }
    if (progress > 0.095) {
        result = max(result, sk_ink_cut(uv,progress,seed.yxwz,
            vec2(0.23,-0.16),vec2(0.7451744023,0.6668696350),1.12,0.032,0.095,4.0));
    }
    if (progress > 0.145) {
        result = max(result, sk_ink_cut(uv,progress,seed.wxyz,
            vec2(0.11,0.02),vec2(0.8775825619,0.4794255386),1.10,0.036,0.145,2.0));
    }
    if (progress > 0.255) {
        result = max(result, sk_ink_cut(uv,progress,seed.zwxy,
            vec2(-0.18,0.16),vec2(0.9358968237,-0.3522742333),1.14,0.034,0.255,3.0));
    }
    if (progress > 0.365) {
        result = max(result, sk_ink_cut(uv,progress,seed,
            vec2(-0.25,0.22),vec2(0.8869949228,-0.4617791755),1.15,0.030,0.365,5.0));
    }
    if (progress > 0.445) {
        result = max(result, sk_ink_cut(uv,progress,seed.zwxy,
            vec2(0.18,0.19),vec2(0.9523335699,0.3050586364),1.10,0.029,0.445,6.0));
    }
    if (progress > 0.515) {
        result = max(result, sk_ink_cut(uv,progress,seed.wxyz,
            vec2(-0.02,-0.24),vec2(0.7109135380,-0.7032794192),1.12,0.027,0.515,7.0));
    }
    if (progress > 0.585) {
        result = max(result, sk_ink_cut(uv,progress,seed.yxwz,
            vec2(0.28,0.08),vec2(0.8253356149,0.5646424734),1.13,0.026,0.585,8.0));
    }

    // Preserve the original eased finish from 82% through 94% exactly.
    float finish = smoothstep(0.82, 0.94, progress);
    result.x = max(result.x, finish);
    result.yz *= 1.0 - finish;
    // At progress >= 0.94 this resolves to (1, 0, 0); animation() can then
    // bypass the entire cut field and use only the incoming workspace sample.
    return clamp(result, 0.0, 1.0);
}

vec4 animation(vec2 uv) {
    float progress = clamp(umbriel_clamped_progress, 0.0, 1.0);
    vec4 scene;
    vec3 cuts = vec3(0.0);

    // Before the first cut starts, the outgoing workspace is the only scene
    // visible. Do not sample the incoming workspace or evaluate cut geometry.
    if (progress <= 0.035) {
        scene = umbriel_sample(uv);
    } else if (progress < 0.266) {
        // The first diagonal begins revealing the incoming scene only after
        // progress 0.266 (its local open curve starts at 0.30). Earlier in this
        // phase only the outgoing scene and the rose edge lighting are visible.
        vec4 outgoingScene = umbriel_sample(uv);
        float blackout = smoothstep(0.035, 0.29, progress);
        vec3 inkBlack = vec3(0.006, 0.003, 0.012);
        scene = vec4(mix(outgoingScene.rgb, inkBlack, blackout), outgoingScene.a);
        cuts = sk_kurohana_step_field(uv, progress, umbriel_random_seed);
    } else if (progress < 0.94) {
        // Both workspaces are required only while the diagonal apertures are
        // actively revealing the incoming scene.
        vec4 outgoingScene = umbriel_sample(uv);
        vec4 incomingScene = umbriel_sample_incoming(uv);
        float blackout = smoothstep(0.035, 0.29, progress);
        vec3 inkBlack = vec3(0.006, 0.003, 0.012);
        vec3 darkOutgoing = mix(outgoingScene.rgb, inkBlack, blackout);
        cuts = sk_kurohana_step_field(uv, progress, umbriel_random_seed);
        scene = mix(vec4(darkOutgoing, outgoingScene.a), incomingScene, cuts.x);
    } else {
        // At 94% the incoming scene is fully revealed and the final 6% is a
        // clean hold. The outgoing sample and all cut calculations are unused.
        scene = umbriel_sample_incoming(uv);
        cuts = vec3(1.0, 0.0, 0.0);
    }

    // Sakura-pink light remains attached to the exact cut edge.
    vec3 roseCore = vec3(1.00, 0.40, 0.70);
    vec3 roseBloom = vec3(1.00, 0.58, 0.84);
    scene.rgb = mix(scene.rgb, roseCore, cuts.y * 0.66);
    scene.rgb = min(scene.rgb + roseBloom * cuts.z * 0.10, vec3(1.0));

    // The S5.9.5 Pearl Sheen petal generator is preserved without changes.
    float energyIn = smoothstep(0.0, 0.055, progress);
    float energyOut = 1.0 - smoothstep(0.90, 1.0, progress);
    float energy = energyIn * energyOut;
    vec2 stormUV = vec2(1.0 - uv.y, uv.x);
    float flowAspect = umbriel_size.y / max(umbriel_size.x, 1.0);
    vec4 petals = vec4(0.0);
    if (energy > 0.001) {
        petals = sk_sakura_storm(stormUV, progress, flowAspect, energy);
    }

    float outAlpha = petals.a + scene.a * (1.0 - petals.a);
    vec3 outRgb = petals.rgb + scene.rgb * (1.0 - petals.a);
    return vec4(outRgb, outAlpha);
}
