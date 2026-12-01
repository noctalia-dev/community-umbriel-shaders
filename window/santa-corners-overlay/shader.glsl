// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Barrulus
// Shared procedural Santa artwork; keep matching copies in the paired shaders.
vec4 over(vec4 b, vec4 f) { return f+b*(1.0-f.a); }
float ink(float d) { return 1.0-smoothstep(-0.65,0.65,d); }
vec4 paint(vec3 c,float d) { float a=ink(d); return vec4(c*a,a); }
float oval(vec2 p,vec2 r) { return (length(p/r)-1.0)*min(r.x,r.y); }
float line(vec2 p,vec2 a,vec2 b,float r) {
    vec2 v=b-a; return length(p-a-v*clamp(dot(p-a,v)/max(dot(v,v),0.001),0.0,1.0))-r;
}
vec4 santa(vec2 p,float blink) {
    vec3 white=vec3(1.0,0.97,0.87), red=vec3(0.8,0.025,0.055);
    vec4 c=paint(vec3(0.24,0.12,0.13),oval(p-vec2(0,2),vec2(12,14)));
    c=over(c,paint(vec3(0.80,0.86,0.88),oval(p-vec2(0,5),vec2(11,12))));
    c=over(c,paint(white,oval(p-vec2(0,6),vec2(9.5,10))));
    c=over(c,paint(vec3(1.0,0.69,0.49),oval(p-vec2(0,-1),vec2(9,8))));
    c=over(c,paint(vec3(0.97,0.32,0.29),oval(vec2(abs(p.x)-6.0,p.y-1.0),vec2(2.7,2))));
    c=over(c,paint(vec3(0.19,0.10,0.09),oval(vec2(abs(p.x)-3.7,p.y+2.0),vec2(1.1,mix(1.45,0.25,blink)))));
    c=over(c,paint(white,line(vec2(abs(p.x),p.y),vec2(2,-5),vec2(5.5,-5.5),0.9)));
    c=over(c,paint(vec3(0.32,0.045,0.04),oval(p-vec2(0,6),vec2(3.4,2.5))));
    c=over(c,paint(white,oval(vec2(abs(p.x)-3.0,p.y-3.8),vec2(4.4,2.4))));
    c=over(c,paint(vec3(1.0,0.52,0.35),oval(p-vec2(0,1.3),vec2(2.5,2.1))));
    // Tapered hat with a floppy tip, broad fur brim and pompom.
    float hat=max(abs(p.x+1.5+0.25*(p.y+9.0))-(10.0+0.52*(p.y+8.0)),max(-23.0-p.y,p.y+8.0));
    c=over(c,paint(red,hat));
    c=over(c,paint(red,line(p,vec2(2,-19),vec2(9,-15),3.2)));
    c=over(c,paint(white,line(p,vec2(-9,-8),vec2(8,-8),2.5)));
    c=over(c,paint(white,length(p-vec2(10,-14))-3.4));
    return c;
}
const float FACE_SCALE=1.40; // Logical pixels per artwork unit.
const float PEEK_SPEED=0.85;
vec4 artwork(vec2 p,vec2 size) {
    vec4 c=vec4(0.0);
    float scale=min(FACE_SCALE,min(size.x,size.y)/100.0);
    for(int i=0;i<4;i++) {
        float id=float(i);
        vec2 side=vec2(mod(id,2.0),floor(id/2.0));
        vec2 inward=1.0-2.0*side;
        float peek=0.5+0.5*sin(umbriel_time*PEEK_SPEED+id*1.8);
        vec2 centre=side*size+inward*vec2(7.0+9.0*peek,10.0+4.0*peek);
        vec2 q=(p-centre)/max(scale,0.01);
        float angle=-inward.x*(0.18+0.08*peek);
        q=mat2(cos(angle),-sin(angle),sin(angle),cos(angle))*q;
        q.x=-q.x; // Mirror the face and hat along with the inward lean.
        if(max(abs(q.x),abs(q.y))>33.0) continue;
        float blink=pow(max(0.0,cos(umbriel_time*1.7+id*2.1)),32.0);
        c=over(c,santa(q,blink));
        vec2 mitten=vec2(abs(q.x)-14.0,q.y-10.0);
        c=over(c,paint(vec3(0.72,0.02,0.045),oval(mitten,vec2(4.0,5.0))));
        c=over(c,paint(vec3(1.0,0.97,0.87),line(vec2(abs(q.x),q.y),vec2(11,13),vec2(17,13),1.4)));
    }
    return c;
}
vec4 window(vec2 uv) {
    vec4 source=umbriel_sample(uv);
    vec2 p=uv*umbriel_size;
    if(min(min(p.x,p.y),min(umbriel_size.x-p.x,umbriel_size.y-p.y))>72.0) return source;
    vec4 art=artwork(p,umbriel_size);
    return vec4(source.rgb*(1.0-art.a)+art.rgb*source.a,source.a);
}
