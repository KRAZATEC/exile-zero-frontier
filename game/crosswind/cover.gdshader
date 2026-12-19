shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform float wind = 0.12;
varying float tip;
void vertex() {
	tip = clamp(VERTEX.y,0.,1.);
	vec3 base = MODEL_MATRIX[3].xyz;
	float sway = sin(TIME*1.36+base.x*.25+base.z*.14)+.27*sin(TIME*3.1+base.z);
	VERTEX.x += tip*tip*wind*sway;
}
void fragment() {
	if (!FRONT_FACING) NORMAL = -NORMAL;
	ALBEDO = pow(COLOR.rgb,vec3(2.2))*(.48+tip*.68);
	ROUGHNESS = .82;
}

