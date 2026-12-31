shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;
uniform float strength;
uniform vec3 tint : source_color;
void fragment(){
	float a = max(0., dot(NORMAL, VIEW));
	ALBEDO = tint;
	ALPHA = strength * .41 * smoothstep(.0,.23,a) * (1.-smoothstep(.21,.57,a));
}
