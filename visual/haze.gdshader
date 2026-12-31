shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_back;
varying vec3 direction;
varying float visibility;
void vertex(){
	direction=NORMAL;
	float range=length((MODELVIEW_MATRIX*vec4(0.,0.,0.,1.)).xyz);
	visibility=smoothstep(3.,9.,range)*(1.-smoothstep(66.,165.,range));
}
void fragment(){
	float light=smoothstep(-.72,.96,direction.y+direction.x*.24);
	ALBEDO=mix(vec3(.59,.69,.85),vec3(1.,.987,.94),light);
	ALPHA=visibility*smoothstep(.04,.56,dot(NORMAL,VIEW))*.93;
}
