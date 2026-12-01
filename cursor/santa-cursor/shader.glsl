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
const float MAX_TRAIL=240.0;
const float FOLLOW_DELAY=0.60; // Sleigh follows where the mouse was, not its current velocity.
const float TRAIL_LIFE=1.50;
const float SNOW_WIDTH=3.4;
// Time-weighted Hermite interpolation from Witchfire / Vampire Wake.
vec2 curve(vec4 p0,vec4 p1,vec4 p2,vec4 p3,float t) {
    vec2 a=p1.xy*umbriel_size, b=p2.xy*umbriel_size;
    float n=length(b-a), dt=max(p2.z-p1.z,0.001);
    vec2 m0=(b-p0.xy*umbriel_size)*dt/max(p2.z-p0.z,0.001);
    vec2 m1=(p3.xy*umbriel_size-a)*dt/max(p3.z-p1.z,0.001);
    m0*=min(1.0,1.5*n/max(length(m0),0.001));
    m1*=min(1.0,1.5*n/max(length(m1),0.001));
    float t2=t*t,t3=t2*t;
    return (2.0*t3-3.0*t2+1.0)*a+(t3-2.0*t2+t)*m0
        +(-2.0*t3+3.0*t2)*b+(t3-t2)*m1;
}
// Walk newest to oldest. One pass measures delayed distance; the second draws
// snow and locates all three figures on exactly the same subdivided curve.
void walk(vec2 here,bool draw,float sleigh,float spacing,
          out float total,out float delayed,out float snow,
          out vec4 lead,out vec4 rear,out vec4 seat,out float newestAge) {
    total=0.0; delayed=0.0; snow=0.0; newestAge=2.0;
    lead=vec4(0.0); rear=lead; seat=lead;
    vec4 newer=vec4(0.0), a=newer, b=newer;
    for(int k=63;k>=0;k--) {
        if(k>=umbriel_pointer_count) continue;
        vec4 h=umbriel_pointer_path[k];
        if(k==umbriel_pointer_count-1) { newer=h; a=h; newestAge=h.z; continue; }
        b=h;
        vec4 older=b;
        if(k>0) older=umbriel_pointer_path[k-1];
        float chord=length((b.xy-a.xy)*umbriel_size);
        if(chord>600.0 || a.z>TRAIL_LIFE || total>=MAX_TRAIL) break;
        if(chord>0.01) {
            vec2 previous=a.xy*umbriel_size;
            for(int j=1;j<=6;j++) {
                float t=float(j)/6.0;
                vec2 point=curve(newer,a,b,older,t);
                vec2 v=point-previous;
                float n=length(v);
                float age0=mix(a.z,b.z,float(j-1)/6.0), age1=mix(a.z,b.z,t);
                float usable=min(n,max(0.0,MAX_TRAIL-total));
                vec2 end=previous+v*(usable/max(n,0.001));
                if(age0<FOLLOW_DELAY) delayed=total+usable*clamp((FOLLOW_DELAY-age0)/max(age1-age0,0.001),0.0,1.0);
                if(draw && usable>0.001) {
                    vec2 direction=-v/max(n,0.001);
                    float d0=sleigh-2.0*spacing, d1=sleigh-spacing;
                    if(d0>=total && d0<total+usable) lead=vec4(mix(previous,end,(d0-total)/usable),direction);
                    if(d1>=total && d1<total+usable) rear=vec4(mix(previous,end,(d1-total)/usable),direction);
                    if(sleigh>=total && sleigh<total+usable) seat=vec4(mix(previous,end,(sleigh-total)/usable),direction);
                    float u=clamp(dot(here-previous,end-previous)/max(usable*usable,0.001),0.0,1.0);
                    float behind=total+u*usable;
                    float fade=1.0-smoothstep(max(sleigh+14.0,160.0),MAX_TRAIL,behind);
                    fade*=1.0-smoothstep(1.1,TRAIL_LIFE,mix(age0,age1,u));
                    snow=max(snow,ink(length(here-mix(previous,end,u))-SNOW_WIDTH)*fade);
                }
                total+=usable;
                previous=point;
            }
        }
        newer=a; a=b;
    }
}
vec4 deer(vec2 p,float stride) {
    vec3 brown=vec3(0.55,0.27,0.09);
    vec4 c=vec4(0.0);
    for(int j=0;j<2;j++) {
        float x=float(j)*8.0-4.0;
        c=over(c,paint(brown,line(p,vec2(x,0),vec2(x+stride*(j==0?1.0:-1.0),7),1.15)));
    }
    c=over(c,paint(brown,oval(p,vec2(8,4))));
    c=over(c,paint(brown,line(p,vec2(5,-1),vec2(9,-8),2.7)));
    c=over(c,paint(vec3(0.70,0.39,0.17),oval(p-vec2(11,-8),vec2(4.4,2.8))));
    c=over(c,paint(vec3(0.9,0.025,0.035),length(p-vec2(15,-8))-1.6));
    c=over(c,paint(vec3(0.08),length(p-vec2(11,-9))-0.8));
    c=over(c,paint(vec3(0.30,0.16,0.07),line(p,vec2(8,-9),vec2(6,-17),0.8)));
    c=over(c,paint(vec3(0.30,0.16,0.07),line(p,vec2(7,-13),vec2(3,-15),0.7)));
    c=over(c,paint(vec3(1.0,0.76,0.17),line(p,vec2(7,-5),vec2(11,-4),0.9)));
    return c;
}
vec4 cursor(vec2 uv) {
    vec4 source=umbriel_sample(uv);
    if(umbriel_pointer_count<2) return source;
    vec2 p=uv*umbriel_size;
    float total,delayed,snow,age;
    vec4 lead,rear,seat;
    walk(p,false,0.0,0.0,total,delayed,snow,lead,rear,seat,age);
    if(total<2.0) return source;
    // Keep the team behind the pointer without extrapolating the recorded path.
    float sleigh=min(max(96.0,delayed),min(total-0.1,MAX_TRAIL-24.0));
    float scale=min(1.0,sleigh/96.0);
    float spacing=28.0*scale;
    float life=(1.0-smoothstep(0.85,1.45,age))*smoothstep(2.0,16.0,total);
    walk(p,true,sleigh,spacing,total,delayed,snow,lead,rear,seat,age);
    vec4 c=vec4(vec3(0.83,0.94,1.0)*snow*0.85*life,snow*0.85*life);
    for(int i=0;i<3;i++) {
        vec4 pose=lead;
        if(i==1) pose=rear;
        if(i==2) pose=seat;
        if(length(pose.zw)<0.1) continue;
        // Follow the curve's slope while keeping the artwork upright.
        float facing=pose.z<0.0?-1.0:1.0;
        vec2 forward=pose.zw;
        vec2 down=facing*vec2(-forward.y,forward.x);
        vec2 delta=(p-pose.xy)/max(scale,0.02);
        vec2 q=vec2(dot(delta,forward),dot(delta,down));
        if(max(abs(q.x),abs(q.y))>34.0) continue;
        vec4 figure=vec4(0.0);
        if(i<2) figure=deer(q+vec2(0.0,6.0),0.0);
        else {
            figure=over(figure,santa((q+vec2(1.0,17.0))/0.48,0.0));
            figure=over(figure,paint(vec3(0.70,0.015,0.045),oval(q+vec2(2.0,5.0),vec2(16.0,6.0))));
            figure=over(figure,paint(vec3(1.0,0.68,0.15),line(q,vec2(-17.0,3.0),vec2(15.0,3.0),1.3)));
            figure=over(figure,paint(vec3(1.0,0.68,0.15),line(q,vec2(15.0,3.0),vec2(19.0,-2.0),1.3)));
        }
        c=over(c,figure*life);
    }
    c*=smoothstep(4.0,10.0,length((uv-umbriel_pointer)*umbriel_size));
    return vec4(source.rgb*(1.0-c.a)+c.rgb*source.a,source.a);
}
