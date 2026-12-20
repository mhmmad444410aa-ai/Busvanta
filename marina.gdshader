shader_type spatial;
render_mode unshaded;
varying vec2 surface;
void vertex(){surface=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 vec2 p=surface;
 float t=TIME*.64;
 float a=sin(p.x*1.9+t)+cos(p.y*3.5+t*.85);
 float b=sin(p.y*6.+a*.95-t)+sin(p.x*2.1+p.y*1.5+t);
 float coast=smoothstep(3.,8.,abs(p.x));
 vec3 sea=mix(vec3(.003,.145,.26),vec3(.014,.55,.57),coast*.78+.25+.085*a+.055*b);
 ALBEDO=max(vec3(.004,.13,.24),sea)+vec3(.095,.195,.17)*smoothstep(1.76,1.98,b);
}
