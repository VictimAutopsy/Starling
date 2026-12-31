shader_type sky;
uniform vec3 pole=vec3(0,1,0);
uniform float air=1.;
uniform vec3 tint : source_color=vec3(.23,.69,.95);
uniform sampler2D cosmos : repeat_enable, filter_linear_mipmap;
float hash(vec3 p){
	p=fract(p*.1031);p+=dot(p,p.yzx+33.33);return fract((p.x+p.y)*p.z);
}
float stars(vec3 d,float frequency,float threshold){
	vec3 p=d*frequency;
	float value=hash(floor(p));
	return smoothstep(threshold,1.,value)*pow(max(0.,1.-length(fract(p)-.5)*1.78),2.);
}
void sky(){
	vec3 d=EYEDIR;
	float y=dot(d,pole);
	vec2 uv=d.xy*.64+d.z*vec2(.27,.14);
	vec3 n=texture(cosmos,uv).rgb;
	vec3 b=texture(cosmos,d.yz*.93+d.x*.26+n.gb*.11).rgb;
	float slice=d.y+.42*d.x+.1*sin(5.*d.z)+.42*(n.g-.5);
	float band=exp(-abs(slice)*4.);
	float mist=smoothstep(.31,.88,n.r*.6+b.r*.55)*band;
	vec3 deep=mix(vec3(.012,.021,.074),vec3(.088,.065,.20),.5+.5*d.y);
	deep+=mist*mix(vec3(.37,.09,.39),vec3(.02,.36,.62),smoothstep(.22,.83,b.g));
	deep+=vec3(.48,.23,.36)*band*band*smoothstep(.48,.93,n.r+b.b*.28)*.44;
	deep+=vec3(1.,.87,.68)*stars(d,163.,.996)*2.7+vec3(.65,.81,1.)*stars(d,398.,.98)*1.6;
	vec3 day=mix(vec3(1.,.88,.69),mix(tint,vec3(.16,.68,.93),.24),smoothstep(-.29,.24,y));
	day=mix(day,vec3(.08,.24,.63),smoothstep(.11,1.,y));
	float cirrus=smoothstep(.5,.78,texture(cosmos,(d.xz+d.y*.12)*vec2(.53,1.62)).r);
	day=mix(day,vec3(1.,.96,.87),cirrus*.39*smoothstep(-.18,.42,y));
	float sun=clamp(dot(d,normalize(vec3(-.73,.37,-.8))),0.,1.);
	day+=vec3(1.,.65,.25)*(.31*pow(sun,14.)+.63*pow(sun,180.));
	COLOR=mix(deep,day,air);
}
