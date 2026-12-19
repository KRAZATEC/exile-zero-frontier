shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
varying vec3 rock;
void vertex() {
	rock = VERTEX;
}
void fragment() {
	vec2 p = rock.xy + rock.z * vec2(.49,.22);
	float grit = fract(52.982 * fract(dot(floor(p*118.),vec2(.06711,.00584))));
	float fold = p.y + p.x*.23 + sin(p.x*2.7)*.084 + sin(p.y*4.9+p.x)*.072;
	float bed = abs(fract(fold*2.1+grit*.026)-.5);
	float bands = fract(fold*16. + grit*.12);
	float edge = 1.-smoothstep(.014,.043,bed);
	vec3 slate = mix(vec3(.046,.063,.098),vec3(.21,.169,.17),bed*1.84);
	ALBEDO = slate*(.57+grit*.35+bands*.19+COLOR.b*.14)+vec3(.13,.141,.15)*edge;
	float copper = step(.9,COLOR.r)*smoothstep(.32,.68,bands*.38+grit*.37+edge+bed*.59);
	ALBEDO = mix(ALBEDO,vec3(.91,.32,.04),copper);
	EMISSION = vec3(.42,.117,.012)*copper;
	ROUGHNESS = .94;
}

