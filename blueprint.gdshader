shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_back;
uniform vec3 tint:source_color=vec3(.21,.98,1.);
varying vec3 point;
void vertex(){point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	float rim=pow(1.-abs(dot(NORMAL,VIEW)),2.);
	float scan=smoothstep(.83,.99,sin(point.y*26.-TIME*3.));
	ALBEDO=tint+vec3(.22)*scan;
	ALPHA=.11+rim*.52+scan*.18;
}
