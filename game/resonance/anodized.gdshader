shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 trim : source_color;
uniform vec3 sole;
uniform float contact;
varying vec3 world;
varying vec3 axis;
float noise_at(vec2 p) {
	vec3 h = fract(vec3(p.xyx)*vec3(0.1031,0.1030,0.0973));
	h += dot(h,h.yzx+33.33);
	return fract((h.x+h.y)*h.z);
}
void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	axis = mat3(MODEL_MATRIX)*NORMAL;
}
void fragment(){
	vec3 n = abs(normalize(axis));
	vec2 panel = n.y>0.7 ? world.xz : (n.x>0.7 ? world.zy : world.xy);
	vec2 f = fract(panel*vec2(0.5,0.333333));
	vec2 gap = min(f,1.-f);
	float fade = 1.-smoothstep(6.,24.,length(VERTEX));
	float seam = (1.-smoothstep(0.001,.008,min(gap.x,gap.y)))*fade;
	float rivet = (1.-smoothstep(.006,.013,length(gap-vec2(.034,.023))))*fade;
	float grain = noise_at(floor(panel*57.));
	float plate = noise_at(floor(panel*vec2(.5,.333333)));
	vec3 pigment = pow(COLOR.rgb,vec3(2.2));
	float falloff = exp(-dot(world.xz-sole.xz,world.xz-sole.xz)*3.9)*contact;
	float shadow = falloff*(1.-smoothstep(.05,.55,abs(world.y-sole.y)));
	ALBEDO = pigment*(.91+.13*plate+.08*grain*fade-.51*seam-.54*shadow)+vec3(rivet*.14);
	METALLIC = .32;
	ROUGHNESS = .48+.17*grain;
	float stripe = abs(fract(world.y*.25)-.32);
	EMISSION = trim*(.014+0.11*exp(-9.*stripe))*(1.-n.y);
}

