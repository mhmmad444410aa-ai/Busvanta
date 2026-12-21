shader_type canvas_item;
render_mode unshaded;
uniform float phase=0.;
uniform bool earned=true;
uniform float brilliance=1.;
const float wedge=0.62831853;
vec3 star_field(vec2 p){
 float a=atan(p.x,-p.y+.00001);
 float u=mod(a+wedge,wedge*2.)-wedge;
 float r=length(p);
 vec2 q=vec2(abs(sin(u)),cos(u))*r;
 vec2 tip=vec2(0.,.418);
 vec2 edge=vec2(.140,-.2253);
 float t=clamp(dot(q-tip,edge)/dot(edge,edge),0.,1.);
 vec2 delta=q-tip-edge*t;
 float sd=length(delta)*sign(delta.x*.2253+delta.y*.14)-.031;
 return vec3(sd,u,a-u);
}
void fragment(){
 vec2 p=UV-vec2(.5,.467);
 vec3 f=star_field(p);
 float aa=clamp(fwidth(f.x)*.62,.003,.023);
 float face=1.-smoothstep(-aa,aa,f.x);
 float depth=star_field(p-vec2(0.,.046)).x;
 float body=1.-smoothstep(-aa,aa,depth);
 float outline=min(depth,f.x);
 float alpha=1.-smoothstep(.008-aa,.016+aa,outline);
 float shadow=.43*(1.-smoothstep(.0,.057,star_field(p-vec2(.006,.069)).x));
 vec2 n=normalize(vec2(dFdx(f.x),dFdy(f.x))+vec2(.00001));
 float key=dot(n,vec2(-.55,-.835));
 float facet=sin(f.z+sign(f.y)*.96-.5);
 float w=clamp(.56-p.y*.85-.14*facet+.11*key,.0,1.);
 vec3 gold=mix(vec3(1.,.50,.018),vec3(1.,.925,.25),w);
 gold+=vec3(.04,.065,.115)*smoothstep(.05,.09,.09-abs(f.y));
 float rim=1.-smoothstep(.018,.047,-f.x);
 vec3 bevel=mix(vec3(.91,.37,.009),vec3(1.,.99,.73),smoothstep(-.8,.96,key));
 gold=mix(gold,bevel,rim);
 gold+=vec3(.07,.19,.36)*exp(-abs(f.x+.041)*225.)*max(.12,key);
 float sweep=fract(TIME*.21+phase)*4.4-1.;
 gold+=vec3(.22,.36,.57)*exp(-pow(abs((p.x+.44*p.y-sweep)*10.),2.))*brilliance;
 vec2 h=p-vec2(-.11,-.162);
 gold+=vec3(.27,.32,.62)*exp(-55.*length(h));
 vec3 layer=mix(vec3(.29,.095,.055),vec3(.91,.34,.006),body);
 vec3 col=mix(layer,gold,face);
 if(!earned){col=mix(vec3(.11,.092,.22),vec3(.47,.46,.65),face*(.5+rim*.47));}
 COLOR=vec4(mix(vec3(.08,.03,.16),col,alpha),max(alpha,shadow)*COLOR.a);
}
