shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_back;
varying float fraction;
void vertex(){
	fraction=clamp(-VERTEX.y/3.8,0.,1.);
	float k=sin(TIME*25.+VERTEX.y*6.)*.035;
	VERTEX.xz*=1.+k;
}
void fragment(){
	float facing=abs(dot(normalize(NORMAL),VIEW));
	float v=clamp(fraction+.045*sin(TIME*17.+fraction*20.),0.,1.);
	ALBEDO=mix(vec3(1.,.96,.75),mix(vec3(.05,.96,1.),vec3(.24,.12,1.),v),smoothstep(.02,.47,v));
	ALPHA=(.32+.68*facing)*(1.-smoothstep(.19,.98,v));
}
