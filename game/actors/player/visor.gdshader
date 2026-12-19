shader_type spatial;
render_mode unshaded;
uniform vec3 tint : source_color;
void fragment() {
	vec3 ray = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.)).xyz;
	float mountains = .13 + .043*sin(24.*ray.x) + .015*cos(32.*ray.z);
	float sky = smoothstep(mountains, mountains+.012, ray.y);
	float rim = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	vec3 ground = tint*(.27+.24*(ray.y+1.));
	vec3 horizon = mix(vec3(1.,.91,.77),tint,smoothstep(.05,.62,ray.y));
	vec3 reflection = mix(ground, horizon,sky);
	reflection += vec3(.86,.87,.78)*pow(max(0.,dot(ray,normalize(vec3(-.5,.54,-.71)))),50.);
	ALBEDO = mix(reflection,vec3(.13,.17,.2),rim);
}
