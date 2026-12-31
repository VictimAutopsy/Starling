shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform float radius;
uniform vec3 color : source_color;
varying float dist;
varying float near_fade;
void vertex(){
	dist=length(VERTEX.xz)/radius;
	near_fade=smoothstep(1.2,12.,length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz));
}
void fragment(){
	float d=dist-1.46;
	float a=sin(79.*d)+.5*sin(185.*d)+.31*cos(275.*d);
	float gap=1.-smoothstep(.002,.009,.014-abs(d-.18));
	ALBEDO=mix(color,vec3(1.,.85,.5),.53+.18*a);
	ALPHA=near_fade*gap*(.62+.16*a)*smoothstep(.0,.017,d)*(1.-smoothstep(.36,.4,d));
}
