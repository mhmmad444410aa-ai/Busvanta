shader_type spatial;
render_mode unshaded;
uniform float direction=1.;
uniform vec3 deep : source_color = vec3(0.025,0.275,0.502);
uniform vec3 shallow : source_color = vec3(0.07,0.78,0.76);
varying vec2 map_pos;
void vertex(){map_pos=VERTEX.xz;}
void fragment(){
 vec2 p=map_pos;
 float t=TIME*.38;
 vec2 q=p+vec2(.21*sin(p.y*1.34+t),.22*cos(p.x*.9-t));
 float row=clamp(round((q.y-.285)/5.03),-2.,2.);
 float offset=direction*sign(q.x)*cos(row*3.14159265)*.385;
 float r=length(vec2(abs(q.x)-3.76,q.y-.285-row*5.03+offset)*vec2(1.,1.42));
 float wave=sin(2.4*q.x+sin(q.y*4.)-t)+cos(q.y*8.5+t*2.5);
 float sand=(1.-smoothstep(2.55,4.65,r))*.72;
 float foam=(1.-smoothstep(.035,.095,abs(r-3.07-.12*sin(3.*t))))*.23*smoothstep(-1.3,.55,wave);
 ALBEDO=mix(deep,shallow,clamp(.13+sand+.046*wave+.09*cos(q.y*.4),0.,1.))+vec3(.28,.69,.72)*(foam+.36*smoothstep(1.86,2.,wave));
}
