shader_type spatial;
varying vec3 wpos;
void vertex(){wpos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	vec2 p=wpos.xz;
	float a=sin(p.x*1.1+p.y*0.72+TIME*0.65);
	float b=sin(p.x*0.43-p.y*1.25-TIME*0.45);
	float foam=pow(max(0.0,sin(p.x*1.7+p.y*0.43+TIME*0.8)),18.0);
	ALBEDO=mix(vec3(0.04,0.19,0.23),vec3(0.13,0.42,0.43),a*b*0.5+0.5)+foam*0.045;
	ROUGHNESS=0.36;
}
