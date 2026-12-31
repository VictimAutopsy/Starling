shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture,filter_linear_mipmap,repeat_disable;
void fragment(){
	vec2 uv=SCREEN_UV;
	vec3 base=textureLod(screen,uv,0.).rgb;
	vec3 broad=textureLod(screen,uv,3.).rgb;
	vec3 glow=max(broad-.69,vec3(0.))*.17;
	vec2 edge=(uv-.5)*vec2(1.04,.96);
	float v=1.-.25*smoothstep(.06,.58,dot(edge,edge));
	vec3 film=base*(1.055-.045*base)+glow;
	film+=vec3(.017,.025,.052)*(1.-smoothstep(.02,.48,base.g));
	COLOR=vec4(film*v,1.);
}
