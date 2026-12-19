shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform float rough : hint_range(0.0,1.0) = 0.7;
uniform float metal : hint_range(0.0,1.0) = 0.1;
uniform float wet : hint_range(0.0,1.0) = 0.0;
uniform float grain_scale = 1.0;
varying vec3 pos;
varying vec3 tint;
varying float up;

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	tint = COLOR.rgb;
	up = max(NORMAL.y,0.);
}
float hash(vec3 p) {
	p = fract(p*vec3(.1031,.1030,.0973));
	p += dot(p,p.yzx + 33.33);
	return fract((p.x+p.y)*p.z);
}
void fragment(){
	vec3 p = pos * grain_scale;
	float grit = hash(floor(p*18.));
	float fleck = hash(floor(p*3.));
	float weather = 0.9 + 0.085*grit + 0.074*fleck;
	float scratches = smoothstep(.97,1.,hash(floor(p*vec3(12.,1.,9.))));
	ALBEDO = tint * (weather - .14*scratches) * (1.-.12*wet);
	METALLIC = metal;
	ROUGHNESS = clamp(rough+.07*grit-.38*up*wet,.15,.95);
}
