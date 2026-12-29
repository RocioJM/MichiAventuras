shader_type canvas_item;
uniform float segundos = 0.0;
void fragment(){
    vec2 p = UV * vec2(1024.,320.);
    float x = p.x;
    float t = segundos;
    float ola = 15. + sin(x*.026 + t*1.7)*3. + sin(x*.064 - t*2.35)*1.6 + sin(.12*x+t)*.55;
    float y = p.y-ola;
    float depth = clamp(y/290.,0.,1.);
    vec3 col = mix(vec3(.10,.71,.72),vec3(.055,.18,.29),sqrt(depth));
    float rays = .5+.5*sin(.042*x+.018*y+sin(t*.72+x*.013)*2.);
    col += vec3(.10,.21,.17)*pow(rays,5.)*exp(-y*.011);
    float shimmer = sin(.063*x+sin(.48*y+t)*3.+t)+.67*sin(.036*x-.31*y-1.6*t);
    float glint = smoothstep(1.13,1.66,shimmer);
    col += vec3(.98,.73,.41)*glint*exp(-y*.032);
    col = mix(col,vec3(.58,.94,.78),.56*exp(-y*.11));
    col = mix(col,vec3(1.,.98,.75),1.-smoothstep(1.,3.,y));
    col += vec3(.6,.68,.59)*smoothstep(.80,.99,sin(.11*x+2.*t))*exp(-abs(y-6.)*.73);
    COLOR = vec4(col,smoothstep(-1.,.5,y));
}
