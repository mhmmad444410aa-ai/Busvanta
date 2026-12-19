shader_type spatial;
render_mode blend_mix;
void fragment(){
 float rim=pow(1.-abs(dot(NORMAL,VIEW)),2.);
 float sky=smoothstep(-.3,.5,reflect(-VIEW,NORMAL).y);
 float glint=smoothstep(.89,.99,sin((SCREEN_UV.x+SCREEN_UV.y*.3)*84.));
 ALBEDO=mix(vec3(.014,.09,.19),vec3(.15,.6,.84),sky*.64+rim*.3)+glint*.14;
 ROUGHNESS=.14;
 ALPHA=.52+rim*.25;
}
