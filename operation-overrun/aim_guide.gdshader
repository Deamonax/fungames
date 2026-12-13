shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
void fragment() {
	float x=abs(UV.x-0.5);
	float rails=smoothstep(0.445,0.46,x)*(1.0-smoothstep(0.48,0.50,x));
	float fade=smoothstep(0.0,0.2,UV.y)*(1.0-smoothstep(0.72,1.0,UV.y));
	float dash=step(0.25,fract(UV.y*8.0+TIME*0.7));
	ALBEDO=vec3(0.15,0.76,0.65);
	ALPHA=(rails*0.32*dash+0.024)*fade;
}