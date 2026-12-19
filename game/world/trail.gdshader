shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
varying vec2 pos;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
float leg(vec2 p, vec2 a, vec2 b) {
	vec2 u = b-a;
	return length(p-a-u*clamp(dot(p-a,u)/dot(u,u),0.,1.));
}
uniform vec2 anchors[5];

void vertex() {
	pos = VERTEX.xz*vec2(1.,-1.);
}
void fragment() {
	float d = min(min(leg(pos,anchors[0],anchors[1]),leg(pos,anchors[1],anchors[2])),
		min(leg(pos,anchors[2],anchors[3]),leg(pos,anchors[3],anchors[4])));
	float lane = leg(pos, anchors[1], anchors[3]);
	d = min(d,lane);
	float n = noise2(pos*.18)*.5+noise2(pos*.79)*.3+noise2(pos*4.4)*.2;
	float dust = noise2(pos*14.);
	float edge = smoothstep(2.25,4.2,d+(n-.5)*4.);
	vec3 gravel = mix(vec3(.30,.205,.185),vec3(.80,.455,.255),noise2(pos*.065)*.8+.2*n);
	vec3 sand = mix(vec3(.645,.408,.284),vec3(.968,.745,.442),n);
	vec3 c = mix(sand,gravel,edge);
	float tracks = abs(d-1.12+.16*sin(pos.x*.15+pos.y*.08));
	c *= 1.-.15*(1.-smoothstep(.11,.28,tracks))*(.6+n);
	c *= .66+.39*n+.13*dust;
	float stripe = 1. - smoothstep(.04,.1,abs(lane-1.85));
	c = mix(c,vec3(.96,.49,.13),stripe*step(.35,fract(dot(pos,vec2(.975,.222))*.32)));
	ALBEDO = c;
	ROUGHNESS = 1.;
}
