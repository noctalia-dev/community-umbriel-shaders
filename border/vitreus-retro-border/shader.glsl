// Vitreus Retro border: moulded putty plastic around the window - a lit lip on
// the top-left edge, a thin accent-coloured edge line, a hard offset shadow in
// deep ink and the console's accent tab protruding above the top edge near the
// left (themes/retro.toml + the Cassette body in bar_glass.plm / snap.plm). The
// frame fill takes the palette's window-background slot so it matches the app
// window; everything is drawn outside the client hole only. Static.

const vec3 PUTTY = vec3(0.839, 0.816, 0.741);  // #d6d0bd fill fallback (tint)
const vec3 INK = vec3(0.169, 0.157, 0.200);    // #2b2833 outline, shadow, tab stroke
const vec3 ACCENT = vec3(0.902, 0.227, 0.227); // #e63a3a tab fill fallback (mint)
const vec3 WARN = vec3(0.659, 0.141, 0.169);   // #a8242b tab bottom strip (mintlo)
const vec3 PALE = vec3(1.0, 0.953, 0.863);     // #fff3dc tab top highlight (onmint)
const vec3 WHITE = vec3(1.0);

const float MT = 3.5;       // slab margin: hole edges + 3.5 land the 1 px edge
                            // line on pixel centres for full coverage
const float SR = 3.0;       // outer corner radius (square-ish, retro rounding 3)
const float OUTLINE = 0.5; // accent edge half-width: ~1 px visible with AA
const float SHX = 4.5;      // hard shadow offset, right
const float SHY = 5.5;      // hard shadow offset, down
const float TAB_X = 44.0;   // tab left edge, from the hole's left corner
const float TAB_W = 72.0;   // tab width
const float TAB_TOP = 14.0; // how far the tab protrudes above the top edge
const float TAB_H = 16.0;   // tab height (bottom overhangs the hole by 2 px)
const float TAB_R = 4.0;    // tab corner radius

// Grip slots wrapping the bottom edge: the overlay draws them inside the
// window, this shader continues the same columns across the border line.
const vec3 SLOT = vec3(0.219, 0.208, 0.248);  // mix(#2b2833, white, 6%) grip fill
const float SLOT_W = 6.0;    // grip slot width
const float SLOT_GAP = 10.5; // grip slot spacing
const float SLOT_IN = 17.0;  // inset from the right edge
const float SLOT_OUT = 4.0;  // how far the slots run past the hole bottom edge

// Signed distance to an axis-aligned rounded rectangle centred on the origin.
float rrect_sd(vec2 p, vec2 half, float r) {
    vec2 q = abs(p) - half + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

// The slab: the hole grown by MT on every side. p in logical px from the
// hole's top-left.
float slab_sd(vec2 p, vec2 size) {
    return rrect_sd(p - size * 0.5, size * 0.5 + vec2(MT), SR);
}

// The accent tab: x in [TAB_X, TAB_X + TAB_W], y in [-TAB_TOP, TAB_H - TAB_TOP].
float tab_sd(vec2 p) {
    vec2 c = p - vec2(TAB_X + TAB_W * 0.5, TAB_H * 0.5 - TAB_TOP);
    return rrect_sd(c, vec2(TAB_W * 0.5, TAB_H * 0.5), TAB_R);
}

// Source-over for premultiplied RGBA: src over dst.
vec4 over(vec4 dst, vec4 src) {
    return src + dst * (1.0 - src.a);
}

// Palette-aware colouring (after community/window/liquid-glass): keep the
// original shade and whiteness, tint with the palette; without a palette the
// hardcoded Retro colours come back untouched.
vec3 theme_color(vec3 original, float position) {
    if (umbriel_palette_count <= 0) return original;
    float value = max(original.r, max(original.g, original.b));
    float white = min(original.r, min(original.g, original.b)) / max(value, 0.0001);
    return value * mix(umbriel_palette_at(position).rgb, vec3(1.0), white * 0.75);
}

vec4 border(vec2 uv) {
    float d = umbriel_border_distance(uv);
    if (d < 0.0) {
        return vec4(0.0); // never paint inside the client hole
    }
    vec2 size = umbriel_border_hole.zw * umbriel_size;
    vec2 p = (uv - umbriel_border_hole.xy) * umbriel_size;
    float aa = 1.0 / max(umbriel_scale, 0.01);
    float sd = slab_sd(p, size);

    // Hard offset shadow in deep ink behind the slab.
    float sh = (1.0 - smoothstep(-aa, aa, slab_sd(p - vec2(SHX, SHY), size))) * 0.55;
    vec4 outc = vec4(INK * sh, sh);

    // Putty fill from the palette's window-background slot, with the lit lip
    // (40% white) along the inner top and left edges, curving around the corner.
    vec3 fill = umbriel_palette_count > 0 ? umbriel_palette_at(0.25).rgb : PUTTY;
    float sideTL = clamp(step(p.y, 0.0) * step(p.x, size.x)
                       + step(p.x, 0.0) * step(p.y, size.y), 0.0, 1.0);
    float lip = sideTL
              * smoothstep(-MT - aa, -MT + aa, sd)
              * (1.0 - smoothstep(-MT + 0.9 - aa, -MT + 0.9 + aa, sd));
    vec3 col = mix(fill, WHITE, 0.40 * lip);
    float plate = 1.0 - smoothstep(-aa, aa, sd);
    outc = over(outc, vec4(col * plate, plate));

    // Thin accent edge (~1 px) after the fill, in the raw palette accent like
    // the Proxy outline; the ink stays on the shadow, tab and details. A
    // sharper AA (half a pixel) keeps the centre pixel at full coverage, so the
    // edge matches the palette slot exactly instead of blending with the fill.
    vec3 edge = umbriel_palette_count > 0 ? umbriel_palette_at(0.0).rgb : ACCENT;
    float eaa = aa * 0.5;
    float band = smoothstep(-eaa, eaa, sd + OUTLINE)
               - smoothstep(-eaa, eaa, sd - OUTLINE);
    band = clamp(band, 0.0, 1.0);
    outc = over(outc, vec4(edge * band, band));

    // The grip slots continue across the bottom border line and wrap the base,
    // cutting over the outline and shadow like the shell's vents.
    vec3 slotCol = theme_color(SLOT, 0.25);
    float syc = size.y + SLOT_OUT * 0.5;
    for (int k = 0; k < 8; k++) {
        float sxc = size.x - SLOT_IN - float(k) * SLOT_GAP;
        float scov = 1.0 - smoothstep(-aa, aa,
            rrect_sd(p - vec2(sxc, syc), vec2(SLOT_W * 0.5, SLOT_OUT * 0.5), 0.0));
        outc = over(outc, vec4(slotCol * scov, scov));
        float slit = 1.0 - smoothstep(-aa, aa,
            rrect_sd(p - vec2(sxc + 3.6, syc), vec2(0.6, SLOT_OUT * 0.5), 0.0));
        slit *= 0.45;
        outc = over(outc, vec4(WHITE * slit, slit));
    }

    // Accent tab: fill, warning bottom strip, pale top highlight, ink outline.
    float td = tab_sd(p);
    float tcover = 1.0 - smoothstep(-aa, aa, td);
    if (tcover > 0.0) {
        vec3 acc = umbriel_palette_count > 0 ? umbriel_palette_at(0.0).rgb : ACCENT;
        vec3 wrn = umbriel_palette_count > 0 ? umbriel_palette_at(0.5).rgb : WARN;
        vec3 tcol = acc;
        // Warning strip across the bottom of the taller tab, pale highlight
        // line near its top.
        float strip = (TAB_H - TAB_TOP) - 3.5;
        tcol = mix(tcol, wrn, smoothstep(strip - aa, strip + aa, p.y));
        float hi = smoothstep(-TAB_TOP + 3.8 - aa, -TAB_TOP + 3.8 + aa, p.y)
                 * (1.0 - smoothstep(-TAB_TOP + 5.4 - aa, -TAB_TOP + 5.4 + aa, p.y));
        tcol = mix(tcol, PALE, hi);
        float tband = (1.0 - smoothstep(-aa, aa, td - 0.6))
                    - (1.0 - smoothstep(-aa, aa, td + 0.6));
        tband = clamp(tband, 0.0, 1.0);
        vec4 tab = vec4(tcol * tcover, tcover);
        tab = over(tab, vec4(INK * tband, tband));
        outc = over(outc, tab);
    }
    return outc;
}
