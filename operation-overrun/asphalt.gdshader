shader_type spatial;
render_mode diffuse_burley;
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 p) {
	vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
varying vec3 world_pos;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	vec2 p=world_pos.xz;
	float grit=noise(p*37.0)*0.5+noise(p*14.0)*0.5;
	float patch=noise(p*0.24);
	float seam=abs(sin(p.y*0.43+noise(p*0.66)*2.0+sin(p.x*0.65)));
	float crack=1.0-smoothstep(0.012,0.035,seam);
	float tire=exp(-pow((abs(p.x)-1.38)*3.6,2.0))*0.16;
	vec3 base=mix(vec3(0.105,0.135,0.14),vec3(0.24,0.26,0.25),patch*0.75+grit*0.25);
	ALBEDO=base*(1.0-crack*0.48-tire);
	ROUGHNESS=mix(0.75,0.98,grit);
}
