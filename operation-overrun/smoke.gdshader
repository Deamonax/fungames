shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float phase=0.0;
void vertex(){
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz,0.0),vec4(INV_VIEW_MATRIX[1].xyz,0.0),vec4(INV_VIEW_MATRIX[2].xyz,0.0),MODEL_MATRIX[3]);
}
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
void fragment(){
	float y=1.0-UV.y;
	float center=0.5+sin(y*4.0+phase+TIME*0.12)*0.12*y;
	float width=mix(0.11,0.45,y);
	float edge=1.0-smoothstep(width*0.3,width,abs(UV.x-center));
	float p=n(vec2(UV.x*8.0,UV.y*5.0+TIME*0.16+phase))*0.6+n(vec2(UV.x*17.0,UV.y*12.0+TIME*0.3))*0.4;
	ALBEDO=mix(vec3(0.20,0.25,0.26),vec3(0.47,0.50,0.48),y);
	ALPHA=edge*smoothstep(0.0,0.12,y)*(1.0-smoothstep(0.45,1.0,y))*smoothstep(0.12,0.7,p)*0.58;
}
