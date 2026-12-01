// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus. Original tinsel artwork.
// Keep shared artwork and controls aligned with the matching border/overlay shader.
const vec3 TINSEL_BASE = vec3(0.95,0.66,0.16);
const vec3 TINSEL_PALE = vec3(1.0,0.97,0.80);
#define TINSEL_RADII umbriel_corner_radius
// Shared tinsel artwork; keep both colour variants and their overlays aligned.
// Rounded perimeter coordinates adapted from Barrulus's Ghostly Tear Border.
const float INTENSITY = 0.96; // 0..1.
const float INNER_REACH = 8.0; // Logical pixels; keep border and overlay in sync.
const float OUTER_REACH = 17.0; // Keep below the border's 20-pixel padding.
const float SHIMMER_SPEED = 0.7; // Lighting rate; foil geometry stays still.
const float STRAND_SPACING = 1.65; // Logical pixels along the garland; try 1.5..2.2.
const float TAU = 6.28318530718;

float tn_offset(float borderWidth) { return 0.0; }

vec4 tn_radii(vec2 clientSize, float borderWidth) {
    return clamp(TINSEL_RADII, 0.0, min(clientSize.x, clientSize.y) * 0.5) + tn_offset(borderWidth);
}

float tn_length(vec2 clientSize, float borderWidth) {
    vec2 size = clientSize + 2.0 * tn_offset(borderWidth);
    return 2.0 * (size.x + size.y) - (2.0 - 1.57079632679) * dot(tn_radii(clientSize, borderWidth), vec4(1.0));
}

// Shared rounded-client arclength aligns the border and its inner overlay.
float tn_perimeter(vec2 coords, vec2 clientSize, float borderWidth) {
    vec2 p = coords + tn_offset(borderWidth);
    vec2 size = clientSize + 2.0 * tn_offset(borderWidth);
    vec4 r = tn_radii(clientSize, borderWidth); // TL, TR, BR, BL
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


float tn_hash(vec2 p) {
    vec3 q=fract(vec3(p.xyx)*vec3(0.1031,0.1030,0.0973));
    q+=dot(q,q.yzx+33.33);
    return fract((q.x+q.y)*q.z);
}
vec4 tn_over(vec4 back,vec3 colour,float a) {
    a=clamp(a,0.0,1.0);
    return vec4(colour*a+back.rgb*(1.0-a),a+back.a*(1.0-a));
}
// Rectangular foil strips have flat ends, with a small bevel-like light ridge.
vec2 tn_strip(vec2 p,vec2 a,vec2 b,float halfWidth,float aa) {
    vec2 line=b-a;
    float len=max(length(line),0.001);
    vec2 tangent=line/len;
    vec2 q=p-(a+b)*0.5;
    vec2 local=vec2(dot(q,tangent),dot(q,vec2(-tangent.y,tangent.x)));
    vec2 box=abs(local)-vec2(len*0.5,halfWidth);
    float distance=length(max(box,0.0))+min(max(box.x,box.y),0.0);
    float alpha=1.0-smoothstep(-aa*0.25,aa,distance);
    float ridge=1.0-smoothstep(0.0,halfWidth+aa,abs(local.y+halfWidth*0.35));
    return vec2(alpha,ridge);
}
vec4 tn_material(float along,float d,float perimeter) {
    float aa=0.60/max(umbriel_scale,0.01);
    float count=max(8.0,floor(perimeter/max(STRAND_SPACING,1.5)));
    float stepSize=perimeter/count;
    float cell=floor(along/stepSize);
    float lightTime=umbriel_time*max(SHIMMER_SPEED,0.0);
    // A shaded tangled core sits behind the individual flat foil ribbons.
    float coreDistance=(d-1.5)/5.5;
    float cylinder=exp(-coreDistance*coreDistance);
    float fleck=tn_hash(vec2(mod(floor(along*1.5),max(floor(perimeter*1.5),1.0)),floor(d*2.0)));
    vec4 result=vec4(0.0);
    result=tn_over(result,TINSEL_BASE*(0.38+0.40*fleck),cylinder*0.98);
    // Bounded local search: seventeen roots, three bent strips per root.
    for(int i=-8;i<=8;++i) {
        float raw=cell+float(i);
        float id=mod(raw,count);
        float r=tn_hash(vec2(id,1.7));
        float s=tn_hash(vec2(id,9.3));
        float z=tn_hash(vec2(id,37.9));
        float w=tn_hash(vec2(id,81.1));
        vec2 p=vec2(along-(raw+0.5)*stepSize,d);
        // Irregular, overlapping zigzags; no stems or branching silhouettes.
        vec2 a=vec2((r-0.5)*13.0,-(3.0+5.0*s));
        vec2 b=vec2((s-0.5)*7.0,-1.0+3.0*z);
        vec2 c=vec2((z-0.5)*11.0,4.0+3.0*w);
        vec2 e=vec2((w-0.5)*16.0,8.0+7.0*r);
        float width=0.60+0.60*z;
        vec3 metal=mix(TINSEL_BASE,TINSEL_PALE,step(0.72,w)*0.45);
        float shimmer=pow(0.5+0.5*sin(lightTime*(0.65+0.35*s)+r*TAU),8.0);
        for(int part=0;part<3;++part) {
            vec2 start=a,end=b;
            if(part==1) { start=b; end=c; }
            if(part==2) { start=c; end=e; }
            vec2 strip=tn_strip(p,start,end,width,aa);
            float fold=tn_hash(vec2(id,float(part)+14.3));
            float shade=0.30+0.55*fold;
            float specular=shimmer*(0.24+0.65*fold);
            vec3 colour=mix(metal*shade,TINSEL_PALE,
                clamp(strip.y*(0.10+specular)+pow(fold,6.0)*0.45,0.0,0.95));
            result=tn_over(result,colour,strip.x*0.98);
        }
    }
    float inner=smoothstep(-INNER_REACH,-INNER_REACH+2.0,d);
    float outer=1.0-smoothstep(OUTER_REACH-2.0,OUTER_REACH,d);
    return result*(inner*outer*clamp(INTENSITY,0.0,1.0));
}

float tn_distance(vec2 point) {
    vec2 halfSize=umbriel_size*0.5;
    vec2 p=point-halfSize;
    float r=p.y<0.0 ? (p.x<0.0?umbriel_corner_radius.x:umbriel_corner_radius.y)
        : (p.x<0.0?umbriel_corner_radius.w:umbriel_corner_radius.z);
    r=clamp(r,0.0,min(halfSize.x,halfSize.y));
    vec2 q=abs(p)-halfSize+r;
    return length(max(q,0.0))+min(max(q.x,q.y),0.0)-r;
}
vec4 window(vec2 uv) {
    vec4 source=umbriel_sample(uv);
    vec2 point=uv*umbriel_size;
    float distance=tn_distance(point);
    if(distance>0.0 || distance<=-INNER_REACH) return source;
    float perimeter=max(tn_length(umbriel_size,0.0),1.0);
    vec4 foil=tn_material(tn_perimeter(point,umbriel_size,0.0),distance,perimeter);
    return vec4(source.rgb*(1.0-foil.a)+foil.rgb*source.a,source.a);
}
