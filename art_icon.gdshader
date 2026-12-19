shader_type canvas_item;
uniform vec2 cell;
uniform float grid = 3.0;
void fragment(){
 vec2 uv=(cell+clamp(UV,vec2(.004),vec2(.996)))/grid;
 if(grid==4.0 && cell.y==3.0 && cell.x==3.0){uv.x=.727+.272*UV.x;}
 vec4 s=texture(TEXTURE,uv);
 float chroma=s.g-max(s.r,s.b);
 float alpha=1.-smoothstep(.09,.85,chroma);
 if(grid==4.0 && cell.y==3.0 && cell.x==2.0 && UV.x>.905){alpha=0.0;}
 s.g=min(s.g,max(s.r,s.b)+.055);
 COLOR=vec4(s.rgb,s.a*alpha)*COLOR.a;
}
