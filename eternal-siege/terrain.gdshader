shader_type spatial;
varying vec3 world_pos;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	vec2 p=world_pos.xz;
	float patch=noise(p*0.55)*0.8+noise(p*2.7)*0.2;
	float grit=noise(p*24.0);
	ALBEDO=mix(vec3(0.12,0.22,0.13),vec3(0.28,0.39,0.20),patch)+grit*0.025;
	ROUGHNESS=0.93;
}
