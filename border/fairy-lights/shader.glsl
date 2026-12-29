// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus. Original Christmas artwork.
// Rounded perimeter coordinates adapted from Barrulus's Ghostly Tear Border.
const float PADDING = 24.0; // Keep equal to effect.toml padding.
const float BULB_SPACING = 28.0; // Approximate logical pixels between bulbs.
const float INTENSITY = 0.95; // 0..1, total artwork opacity.
const float TWINKLE = 0.28; // 0..1, gentle variation; zero gives steady lights.
const bool WARM_WHITE = false; // true gives a warm-white-only string.
const bool USE_PALETTE = true; // false: original red/green/warm-white   
const float WARMTH = 1.0; // 0.0 = pure accent, 1.0 = full warm white   
const float TAU = 6.28318530718;

float fl_offset(float borderWidth) { return min(borderWidth * 0.5, 3.0) + 2.0; }

vec4 fl_radii(vec2 clientSize, float borderWidth) {
    return clamp(umbriel_border_radius, 0.0, min(clientSize.x, clientSize.y) * 0.5) + fl_offset(borderWidth);
}

float fl_length(vec2 clientSize, float borderWidth) {
    vec2 size = clientSize + 2.0 * fl_offset(borderWidth);
    return 2.0 * (size.x + size.y) - (2.0 - 1.57079632679) * dot(fl_radii(clientSize, borderWidth), vec4(1.0));
}

vec3 shift_temp(vec3 c) {
    // Warm: boost R, reduce B. Cool: the reverse.
    vec3 tint = mix(vec3(1.0), vec3(1.12, 1.0, 0.82), WARMTH);
    return c * tint;
}

// Rounded arclength gives the local wisps an even scale through corners.
float fl_perimeter(vec2 coords, vec2 clientSize, float borderWidth) {
    vec2 p = coords + fl_offset(borderWidth);
    vec2 size = clientSize + 2.0 * fl_offset(borderWidth);
    vec4 r = fl_radii(clientSize, borderWidth); // TL, TR, BR, BL
    const float quarter = 1.57079632679;
    float top = size.x - r.x - r.y;
    float right_start = top + quarter * r.y;
    float br_start = right_start + size.y - r.y - r.z;
    float bottom_start = br_start + quarter * r.z;
    float bl_start = bottom_start + size.x - r.z - r.w;
    float left_start = bl_start + quarter * r.w;
    float tl_start = left_start + size.y - r.w - r.x;
    if (p.x >= size.x - r.y && p.y <= r.y)
        return top + r.y * atan(max(p.x - size.x + r.y, 0.00001), max(r.y - p.y, 0.00001));
    if (p.x >= size.x - r.z && p.y >= size.y - r.z)
        return br_start + r.z * atan(max(p.y - size.y + r.z, 0.00001), max(p.x - size.x + r.z, 0.00001));
    if (p.x <= r.w && p.y >= size.y - r.w)
        return bl_start + r.w * atan(max(r.w - p.x, 0.00001), max(p.y - size.y + r.w, 0.00001));
    if (p.x <= r.x && p.y <= r.x)
        return tl_start + r.x * atan(max(r.x - p.y, 0.00001), max(r.x - p.x, 0.00001));
    vec4 distances = abs(vec4(p.y, p.x - size.x, p.y - size.y, p.x));
    float nearest = min(min(distances.x, distances.y), min(distances.z, distances.w));
    if (nearest == distances.x) return clamp(p.x - r.x, 0.0, top);
    if (nearest == distances.y) return right_start + clamp(p.y - r.y, 0.0, size.y - r.y - r.z);
    if (nearest == distances.z) return bottom_start + clamp(size.x - r.z - p.x, 0.0, size.x - r.z - r.w);
    return left_start + clamp(size.y - r.w - p.y, 0.0, size.y - r.w - r.x);
}

// Return a position and outward normal on the same rounded cable path.
vec4 fl_point(float s, vec2 clientSize, float borderWidth) {
    float offset = fl_offset(borderWidth);
    vec2 size = clientSize + 2.0 * offset;
    vec4 r = fl_radii(clientSize, borderWidth);
    const float quarter = 1.57079632679;
    float n = size.x - r.x - r.y;
    if (s < n) return vec4(vec2(r.x+s, 0.0)-offset, 0.0, -1.0);
    s -= n; n = quarter*r.y;
    if (s < n) {
        float a = s/r.y;
        vec2 normal = vec2(sin(a), -cos(a));
        return vec4(vec2(size.x-r.y, r.y)+r.y*normal-offset, normal);
    }
    s -= n; n = size.y-r.y-r.z;
    if (s < n) return vec4(vec2(size.x,r.y+s)-offset, 1.0, 0.0);
    s -= n; n = quarter*r.z;
    if (s < n) {
        float a = s/r.z;
        vec2 normal = vec2(cos(a),sin(a));
        return vec4(vec2(size.x-r.z,size.y-r.z)+r.z*normal-offset,normal);
    }
    s -= n; n = size.x-r.z-r.w;
    if (s < n) return vec4(vec2(size.x-r.z-s,size.y)-offset, 0.0, 1.0);
    s -= n; n = quarter*r.w;
    if (s < n) {
        float a = s/r.w;
        vec2 normal = vec2(-sin(a),cos(a));
        return vec4(vec2(r.w,size.y-r.w)+r.w*normal-offset,normal);
    }
    s -= n; n = size.y-r.w-r.x;
    if (s < n) return vec4(vec2(0.0,size.y-r.w-s)-offset, -1.0, 0.0);
    s -= n;
    float a = s/r.x;
    vec2 normal = vec2(-cos(a),-sin(a));
    return vec4(vec2(r.x)+r.x*normal-offset,normal);
}

vec4 fl_over(vec4 back, vec3 colour, float opacity) {
    float a = clamp(opacity, 0.0, 1.0);
    return vec4(colour*a + back.rgb*(1.0-a), a + back.a*(1.0-a));
}

vec4 border(vec2 uv) {
    vec2 size = umbriel_border_hole.zw * umbriel_size;
    if (min(size.x,size.y) <= 0.0) return vec4(0.0);
    float width = max(0.0, (umbriel_size.y-size.y)*0.5-PADDING);
    float offset = fl_offset(width);
    float d = umbriel_border_distance(uv);
    if (d < 0.0 || d > offset+20.0) return vec4(0.0);
    float aa = 0.7/max(umbriel_scale,0.01);
    vec2 point = (uv-umbriel_border_hole.xy)*umbriel_size;
    float perimeter = max(fl_length(size,width),1.0);
    // A whole number of bulbs closes the string without a gap at the seam.
    float count = max(4.0,floor(perimeter/max(BULB_SPACING,16.0)+0.5));
    float spacing = perimeter/count;
    float along = fl_perimeter(point,size,width);
    float cable = abs(d-offset);
    vec4 result = vec4(0.0);
    result = fl_over(result,vec3(0.015,0.045,0.027),
        (1.0-smoothstep(0.9,1.5+aa,cable))*0.75);
    result = fl_over(result,vec3(0.09,0.24,0.12),
        (1.0-smoothstep(0.25,0.6+aa,cable))*0.85);
    float cell = floor(along/spacing);
    // Only adjacent bulbs can reach this pixel; no loop over the full string.
    for (int j = -1; j <= 1; ++j) {
        float id = mod(cell+float(j),count);
        vec4 anchor = fl_point((id+0.5)*spacing,size,width);
        vec2 normal = anchor.zw;
        vec2 tangent = vec2(-normal.y,normal.x);
        vec2 relative = point-anchor.xy;
        vec2 p = vec2(dot(relative,tangent),dot(relative,normal));
        float phase = id*2.399963;
        float breath = 1.0-clamp(TWINKLE,0.0,1.0)*
            (0.5+0.5*sin(umbriel_time*1.4+phase));
		vec3 accent = USE_PALETTE && umbriel_palette_count > 0
            ? umbriel_palette_at(0.0).rgb
			: vec3(1.0, 0.09, 0.045);
		vec3 second = USE_PALETTE && umbriel_palette_count > 0
			? umbriel_palette_at(0.5).rgb
			: vec3(0.12, 0.92, 0.31);   
		vec3 warm = mix(accent, vec3(1.0, 0.97, 0.82), 0.65);
		// vec3 warm = USE_PALETTE && umbriel_palette_count > 0
		// 		? umbriel_palette_at(0.75).rgb
		// 		: vec3(0.12, 0.92, 0.31);   
		vec3 colour = accent;
		if (mod(id, 3.0) > 0.5) colour = second;
		if (mod(id, 3.0) > 1.5 || WARM_WHITE) colour = warm;
		colour = shift_temp(colour);   
        vec2 bulb = p-vec2(0.0,5.6);
        float halo = exp(-dot(bulb,bulb)/46.0)*0.26*breath;
        result = fl_over(result,colour,halo);
        // Small green socket joins the bulb to the cable.
        float socket = max(abs(p.x)-1.9,abs(p.y-1.3)-1.8);
        result = fl_over(result,vec3(0.06,0.18,0.09),
            (1.0-smoothstep(-aa,aa,socket))*0.95);
        float ellipse = length(bulb/vec2(3.2,4.4));
        float body = 1.0-smoothstep(1.0-aa/3.2,1.0+aa/3.2,ellipse);
        vec3 glass = mix(colour*0.45,colour,clamp(1.2-ellipse*0.45,0.0,1.0));
        result = fl_over(result,glass*(0.72+0.28*breath),body*0.96);
        float filament = exp(-dot(bulb/vec2(1.05,2.65),bulb/vec2(1.05,2.65)));
        result = fl_over(result,mix(colour,vec3(1.0,0.97,0.82),0.8),
            filament*0.9*breath);
        float glint = length(bulb-vec2(-0.9,-1.7));
        result = fl_over(result,vec3(1.0,0.98,0.88),
            (1.0-smoothstep(0.25,0.8+aa,glint))*0.65*body);
    }
    return result * clamp(INTENSITY,0.0,1.0)
        * (1.0-smoothstep(offset+17.0,offset+20.0,d));
}
