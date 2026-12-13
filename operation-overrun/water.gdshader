shader_type spatial;
render_mode cull_back;
void fragment() {
	vec2 p = UV * 85.0;
	float t = TIME * 0.55;
	float waves = sin(p.x*1.2+p.y*0.75+t) * sin(p.y*1.7-p.x*0.3-t);
	float ripples = pow(max(0.0, sin(p.y*2.7 + sin(p.x)*1.8 + t)), 18.0);
	ALBEDO = mix(vec3(0.08,0.20,0.24),vec3(0.19,0.39,0.42),waves*0.5+0.5) + ripples*0.035;
	ROUGHNESS = 0.29;
	METALLIC = 0.24;
}
