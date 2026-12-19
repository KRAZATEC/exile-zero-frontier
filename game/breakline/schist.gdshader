shader_type spatial;
varying vec3 stone;
float hash_pt(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.107,.119,.139));
	q += dot(q,q.zyx+31.7);
	return fract((q.x+q.y)*q.z);
}
float layer(vec2 p) {
	vec2 f = fract(p);
	f = f*f*(3.-2.*f);
	vec2 b = floor(p);
	return mix(mix(hash_pt(b),hash_pt(b+vec2(1,0)),f.x),mix(hash_pt(b+vec2(0,1)),hash_pt(b+vec2(1)),f.x),f.y);
}
void vertex() {
	stone = VERTEX;
}
void fragment() {
	vec2 p = stone.xy + stone.z*vec2(.54,.27);
	float fold = layer(p*1.7)+.27*layer(p*5.1)+.12*layer(p*13.);
	float s = p.y+p.x*.21+fold*.48;
	float strata = layer(vec2(p.x*2.,s*21.));
	float seam = 1.-smoothstep(.012,.061,abs(fract(s*1.78)-.5));
	float grit = hash_pt(floor(p*125.));
	float flake = layer(p*26.);
	float copper = step(.9,COLOR.r)*smoothstep(.29,.62,flake+.13*grit);
	vec3 slate = mix(vec3(.027,.038,.068),vec3(.21,.154,.146),fold*.78);
	ALBEDO = slate*(.36+strata*.54+grit*.19+flake*.29+COLOR.b*.32)+vec3(.14,.15,.19)*seam;
	ALBEDO = mix(ALBEDO,vec3(.93,.38,.061),copper);
	EMISSION = vec3(1.,.44,.05)*copper*.49;
	ROUGHNESS = .85-.51*copper;
	METALLIC = copper*.49;
}

