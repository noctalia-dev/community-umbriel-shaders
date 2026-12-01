// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus
// Original artwork; rounded path adapted from Barrulus's Diya Lights.
// Keep shared artwork and controls aligned with the matching border/overlay shader.
#define PARADE_RADII umbriel_corner_radius
const float RUN_SPEED = 105.0; // Logical pixels per second.
const float DROP_INTERVAL = 0.42;
const float DROP_LIFETIME = 4.6; // Keep <= 11 * DROP_INTERVAL.
const float UNICORN_SCALE = 0.65; // Compact artwork, keep <= 0.65 with shipped reach.
const float INNER_REACH = 30.0;
const float OUTER_REACH = 22.0;
const float HOOF_OUTSET = 8.0; // Feet outside, belly straddles the client edge.
const float PI = 3.14159265359;
float parade_offset(vec2 clientSize) { return 0.0; }

vec4 parade_radii(vec2 clientSize, float borderWidth) {
    return clamp(PARADE_RADII, 0.0, min(clientSize.x,clientSize.y)*0.5);
}

float parade_length(vec2 clientSize, float borderWidth) {
    vec2 size = clientSize + 2.0 * parade_offset(clientSize);
    return 2.0 * (size.x + size.y) - (2.0 - 1.57079632679) * dot(parade_radii(clientSize, borderWidth), vec4(1.0));
}

// Return a position and outward normal on the same rounded cable path.
vec4 parade_point(float s, vec2 clientSize, float borderWidth) {
    float offset = parade_offset(clientSize);
    vec2 size = clientSize + 2.0 * offset;
    vec4 r = parade_radii(clientSize, borderWidth);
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
    float a = s/max(r.x,0.00001);
    vec2 normal = vec2(-cos(a),-sin(a));
    return vec4(vec2(r.x)+r.x*normal-offset,normal);
}

vec4 over(vec4 back, vec4 front) { return front + back * (1.0-front.a); }
float segment(vec2 p, vec2 a, vec2 b) {
    vec2 v=b-a;
    return length(p-a-v*clamp(dot(p-a,v)/max(dot(v,v),0.001),0.0,1.0));
}
float oval(vec2 p, vec2 r) { return (length(p/r)-1.0)*min(r.x,r.y); }
float triangle(vec2 p, vec2 a, vec2 b, vec2 c) {
    vec2 ab=b-a, bc=c-b, ca=a-c;
    vec2 ap=p-a, bp=p-b, cp=p-c;
    float x=ab.x*ap.y-ab.y*ap.x, y=bc.x*bp.y-bc.y*bp.x, z=ca.x*cp.y-ca.y*cp.x;
    float d=min(segment(p,a,b),min(segment(p,b,c),segment(p,c,a)));
    return ((x>=0.0 && y>=0.0 && z>=0.0)||(x<=0.0 && y<=0.0 && z<=0.0)) ? -d : d;
}
vec4 fill(float d, vec3 rgb) {
    float aa=0.65/max(umbriel_scale,0.1);
    float a=1.0-smoothstep(-aa,aa,d);
    return vec4(rgb*a,a);
}
vec4 ink(float d, vec3 rgb) {
    return over(fill(d-0.65,vec3(0.26,0.12,0.36)),fill(d+0.15,rgb));
}
vec3 rainbow(float x) { return 0.62+0.36*cos(6.2831853*(x+vec3(0.0,0.33,0.67))); }
vec2 rotate(vec2 p,float a) { return vec2(cos(a)*p.x-sin(a)*p.y,sin(a)*p.x+cos(a)*p.y); }

// Local up points inward: the belly straddles the edge and legs run outside.
vec4 unicorn(vec2 p, float t, float id) {
    vec4 c=vec4(0.0);
    float stride=t*13.0+id*2.0;
    p.y+=1.2*abs(sin(stride));
    // Flowing striped rainbow tail behind the rump.
    for(int k=0;k<5;k++) {
        float f=float(k);
        vec2 a=vec2(-11.0,-16.0+f*0.6);
        vec2 b=vec2(-20.0,-14.0+f*1.0+2.0*sin(stride*0.5+f*0.3));
        vec2 e=vec2(-28.0,-19.0+f*1.5+2.0*sin(stride*0.5+f*0.3-1.0));
        c=over(c,fill(min(segment(p,a,b),segment(p,b,e))-1.15,rainbow(f*0.16+id*0.18)));
    }
    // Four articulated legs with alternating knees and little plum hooves.
    for(int k=0;k<4;k++) {
        float f=float(k), side=mod(f,2.0);
        float x=k<2 ? -7.0 : 8.0;
        float swing=sin(stride+f*PI*0.85);
        vec2 hip=vec2(x,-12.0);
        vec2 knee=vec2(x+swing*4.0,-6.0);
        vec2 hoof=vec2(x+swing*7.0,-1.0-3.0*max(0.0,cos(stride+f*PI*0.85)));
        c=over(c,ink(min(segment(p,hip,knee),segment(p,knee,hoof))-1.3,
            mix(vec3(0.69,0.67,0.89),vec3(0.99,0.94,1.0),side)));
        c=over(c,fill(oval(p-hoof,vec2(2.4,1.4)),vec3(0.50,0.22,0.65)));
    }
    c=over(c,ink(oval(p-vec2(0.0,-16.0),vec2(12.5,7.0)),vec3(0.97,0.94,1.0)));
    c=over(c,fill(oval(p-vec2(-2.0,-18.0),vec2(7.5,2.5)),vec3(1.0)));
    c=over(c,ink(segment(p,vec2(8.0,-17.0),vec2(12.0,-27.0))-4.0,vec3(0.98,0.94,1.0)));
    // Mane curls down the back of the neck.
    for(int k=0;k<4;k++) {
        float f=float(k);
        c=over(c,ink(oval(p-vec2(8.0-f*0.8,-28.0+f*3.0),vec2(3.0,2.4)),rainbow(f*0.19+id*0.18)));
    }
    c=over(c,ink(triangle(p,vec2(9.0,-29.0),vec2(8.5,-36.0),vec2(14.0,-30.0)),vec3(0.99,0.89,0.96)));
    // Distinct gold unicorn horn, protruding beyond the forehead.
    c=over(c,ink(triangle(p,vec2(15.0,-30.0),vec2(22.0,-41.0),vec2(19.0,-29.0)),vec3(1.0,0.78,0.25)));
    c=over(c,ink(oval(p-vec2(16.0,-27.0),vec2(7.0,4.5)),vec3(1.0,0.96,1.0)));
    c=over(c,fill(oval(p-vec2(21.0,-25.0),vec2(3.5,2.8)),vec3(1.0,0.76,0.85)));
    c=over(c,fill(length(p-vec2(16.5,-28.5))-1.0,vec3(0.15,0.08,0.22)));
    c=over(c,fill(length(p-vec2(16.7,-28.9))-0.35,vec3(1.0)));
    // Christmas scarf and a streaming red ribbon.
    c=over(c,ink(segment(p,vec2(8.0,-23.0),vec2(15.0,-22.0))-1.5,vec3(0.92,0.12,0.26)));
    c=over(c,ink(segment(p,vec2(8.0,-23.0),vec2(-1.0,-25.0+sin(stride)*1.5))-1.1,vec3(0.92,0.12,0.26)));
    return c;
}

// A soft, lobed gas burst condenses into a ribbon-wrapped present.
vec4 decoration(vec2 p,float id,float age) {
    vec3 gold=vec3(1.0,0.78,0.22);
    vec3 colour=mix(vec3(0.93,0.12,0.25),vec3(0.12,0.76,0.43),mod(id,2.0));
    float puffFade=smoothstep(0.0,0.07,age)*(1.0-smoothstep(0.32,0.90,age));
    float burst=1.0-exp(-age*13.0);
    float condense=smoothstep(0.25,0.85,age);
    vec4 gas=vec4(0.0);
    if(puffFade>0.001) {
        for(int k=0;k<6;k++) {
            float f=float(k);
            float angle=f*PI/3.0+id*0.8;
            vec2 centre=vec2(cos(angle),sin(angle))*mix(6.0*burst,0.6,condense);
            float radius=mix(1.0,4.0,burst)*(1.0-0.35*condense);
            float a=(1.0-smoothstep(radius*0.45,radius+1.3,length(p-centre)))*puffFade*0.60;
            vec3 tint=mix(rainbow(id*0.13+f*0.10),vec3(1.0),0.35);
            gas=over(gas,vec4(tint*a,a));
        }
    }
    float solid=smoothstep(0.35,0.88,age);
    float grow=mix(0.35,1.0,solid);
    float tumble=(1.0-smoothstep(0.65,1.2,age))*sin(age*7.0+id)*0.85;
    vec2 q=rotate(p,tumble)/grow;
    vec4 gift=ink(max(abs(q.x)-5.0,abs(q.y)-4.5),colour);
    gift=over(gift,fill(min(max(abs(q.x)-0.8,abs(q.y)-4.5),max(abs(q.x)-5.0,abs(q.y)-0.8)),gold));
    gift=over(gift,fill(abs(oval(q-vec2(-1.8,-5.5),vec2(1.9,1.3)))-0.6,gold));
    gift=over(gift,fill(abs(oval(q-vec2(1.8,-5.5),vec2(1.9,1.3)))-0.6,gold));
    return over(gas,gift*solid);
}

vec4 parade_art(vec2 point, vec2 size, float d) {
    if(d < -INNER_REACH || d > OUTER_REACH || min(size.x,size.y)<48.0) return vec4(0.0);
    float perimeter=max(parade_length(size,0.0),1.0);
    float t=umbriel_time;
    float scale=UNICORN_SCALE*clamp(min(size.x,size.y)/160.0,0.45,1.0);
    float foot=HOOF_OUTSET*scale/UNICORN_SCALE;
    // Narrow rainbow ribbon crosses the client edge and supports the outer hooves.
    // Stripes follow signed distance, so they remain aligned through every corner.
    float ribbonDistance=d-(foot-5.0);
    float ribbonMask=1.0-smoothstep(5.8,6.5,abs(ribbonDistance));
    vec3 ribbon=rainbow((ribbonDistance+6.0)/15.0);
    float silk=0.80+0.12*cos(ribbonDistance*0.65);
    vec4 c=vec4(ribbon*silk*ribbonMask*0.88,ribbonMask*0.88);
    c=over(c,fill(abs(d-foot)-0.35,vec3(1.0,0.91,1.0))*0.65);
    for(int runner=0;runner<3;runner++) {
        float id=float(runner);
        float offset=id*perimeter/3.0;
        float tick=floor(t/DROP_INTERVAL+id/3.0);
        // Reconstruct fixed birth positions; ornaments stay where deposited.
        for(int j=0;j<11;j++) {
            float birth=(tick-float(j)-id/3.0)*DROP_INTERVAL;
            float age=t-birth;
            if(age<0.0 || age>DROP_LIFETIME) continue;
            vec4 f=parade_point(mod(birth*RUN_SPEED+offset-15.0*scale,perimeter),size,0.0);
            vec2 tangent=vec2(-f.w,f.z);
            float dropId=tick-float(j)+id;
            float side=mod(dropId,2.0)<0.5 ? -1.0 : 1.0;
            float settle=smoothstep(0.12,1.10,age);
            // Alternate landing lanes either side of the actual window edge.
            float target=side<0.0 ? -2.5 : foot-1.5;
            float launch=foot-16.0*scale;
            float height=mix(launch,target,settle)
                +side*5.0*sin(PI*settle)
                +side*1.4*abs(sin(max(age-1.1,0.0)*12.0))*exp(-max(age-1.1,0.0)*7.0);
            vec2 centre=f.xy+f.zw*height-tangent*(6.0*settle*scale);
            vec2 delta=(point-centre)/scale;
            vec2 p=vec2(dot(delta,tangent),dot(delta,f.zw));
            if(max(abs(p.x),abs(p.y))>12.0) continue;
            float fade=1.0-smoothstep(DROP_LIFETIME-1.0,DROP_LIFETIME,age);
            c=over(c,decoration(p,mod(tick-float(j)+id,18.0),age)*fade);
        }
    }
    for(int runner=0;runner<3;runner++) {
        float id=float(runner);
        vec4 f=parade_point(mod(t*RUN_SPEED+id*perimeter/3.0,perimeter),size,0.0);
        vec2 delta=(point-f.xy-f.zw*foot)/scale;
        vec2 p=vec2(dot(delta,vec2(-f.w,f.z)),dot(delta,f.zw));
        if(p.x < -32.0 || p.x>28.0 || p.y < -44.0 || p.y>4.0) continue;
        c=over(c,unicorn(p,t,id));
    }
    return c*smoothstep(-INNER_REACH,-INNER_REACH+1.0,d)
        *(1.0-smoothstep(OUTER_REACH-1.0,OUTER_REACH,d));
}

float parade_distance(vec2 point) {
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
    float d=parade_distance(point);
    if(d>0.0 || d<=-INNER_REACH) return source;
    vec4 art=parade_art(point,umbriel_size,d);
    return vec4(source.rgb*(1.0-art.a)+art.rgb*source.a,source.a);
}
