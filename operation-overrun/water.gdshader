shader_type spatial;
render_mode cull_back;
varying vec3 world_pos;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	vec2 p=world_pos.xz;
	float t=TIME*0.6;
	float wave=sin(p.x*0.64+p.y*0.8+t)*sin(p.y*0.4-p.x*0.33-t*0.8);
	float fine=sin(p.x*2.7+p.y*1.6+t*1.4)*sin(p.x*1.3-p.y*2.2+t);
	float crest=pow(max(0.0,sin(p.y*0.9+sin(p.x*0.37+t)*1.5+t)),18.0);
	ALBEDO=mix(vec3(0.028,0.075,0.10),vec3(0.075,0.18,0.21),wave*0.5+0.5)+crest*vec3(0.035,0.045,0.045);
	ROUGHNESS=0.28+fine*0.07;
	METALLIC=0.12;
}