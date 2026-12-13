shader_type spatial;
varying vec3 world_pos;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	vec2 p=world_pos.xz*2.0;
	p.x+=floor(p.y)*0.5;
	vec2 f=fract(p);
	float edge=smoothstep(0.02,0.09,min(min(f.x,1.0-f.x),min(f.y,1.0-f.y)));
	float tone=hash(floor(p));
	vec3 stone=mix(vec3(0.35,0.28,0.19),vec3(0.57,0.47,0.32),tone);
	ALBEDO=mix(vec3(0.24,0.22,0.16),stone,edge);
	ROUGHNESS=0.88;
}
