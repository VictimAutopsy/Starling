shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform float brightness;
void vertex(){
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		vec4(INV_VIEW_MATRIX[0].xyz * length(MODEL_MATRIX[0].xyz),0.),
		vec4(INV_VIEW_MATRIX[1].xyz * length(MODEL_MATRIX[1].xyz),0.),
		INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment(){
	float radial = max(0.,1.-length(UV-.5)*2.);
	ALBEDO = COLOR.rgb;
	ALPHA = .62 * brightness * radial * radial * smoothstep(70.,480.,-VERTEX.z);
}
