shader_type sky;

// A crescent ice giant over the eastern fault. All directions are world space.
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float grain(vec2 p) {
	vec2 f = fract(p);
	f = f*f*(3.0-2.0*f);
	vec2 i = floor(p);
	return mix(mix(hash(i), hash(i+vec2(1.,0.)), f.x), mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x), f.y);
}
uniform float dusk = 0.0;
void sky() {
	vec3 d = EYEDIR;
	float h = max(d.y,0.);
	vec3 col = mix(vec3(1.0,.822,.642),vec3(.28,.565,.655),smoothstep(-.06,.35,h));
	col = mix(col,vec3(.055,.185,.30),sqrt(h)*.94);
	vec3 sun = normalize(vec3(-.42,.54,-.76));
	float glare = max(0.,dot(d,sun));
	col += vec3(.94,.65,.4)*(pow(glare,8.)*.28 + pow(glare,100.)*.5 + smoothstep(.9996,.9998,glare));
	if(dusk>.001){
		vec3 deep = mix(vec3(.16,.127,.21),vec3(.009,.018,.068),smoothstep(.0,.44,h));
		vec2 grid=d.xz/(h+.31)*132.;
		float star=hash(floor(grid));
		float dot_light=1.-smoothstep(.025,.18,length(fract(grid)-.5));
		deep+=vec3(.79,.91,1.)*dot_light*step(.986,star)*smoothstep(.025,.21,h)*1.9;
		col=mix(col,deep,dusk);
	}
	vec3 axis = normalize(vec3(.93,.295,-.41));
	vec3 right = normalize(cross(axis,vec3(0.,1.,0.)));
	vec3 up = cross(right,axis);
	vec2 p = vec2(dot(right,d),dot(up,d))/.151;
	float r = length(p);
	vec2 uv = mat2(vec2(.938,-.347),vec2(.347,.938))*p;
	float ring = length(uv*vec2(1.,5.8));
	float bands = smoothstep(1.27,1.31,ring)*(1.-smoothstep(2.1,2.14,ring));
	bands *= (.42+.09*sin(118.*ring)+.1*sin(54.*ring))*(1.-.85*step(1.78,ring)*step(ring,1.86));
	if (dot(axis,d)>0.) {
		if (r < 1.) {
			vec3 n = vec3(p,sqrt(1.-r*r));
			float shade = pow(clamp(dot(n,normalize(vec3(-.84,.52,.12))),0.,1.),.65);
			float strata = grain(uv*vec2(2.,26.))+.33*grain(uv*vec2(8.,85.));
			vec3 moon = mix(vec3(.16,.32,.42),vec3(.99,.88,.72),shade*(.77+.27*strata));
			moon += .26*pow(r,12.);
			col = mix(col,moon,.85*smoothstep(.0,.27,h));
		}
		if (r>=1. || uv.y<0.) {
			col = mix(col, vec3(1.,.91,.74), bands*smoothstep(0.,.16,h));
		}
	}
	vec2 cloud = d.xz/(h+.085)*vec2(2.,4.);
	float f = grain(cloud)*.55 + grain(cloud*2.7)*.29 + grain(cloud*6.3)*.16;
	col = mix(col, mix(vec3(1.,.906,.78),vec3(.14,.19,.32),dusk),smoothstep(.58,.85,f)*.42*smoothstep(.0,.15,h));
	COLOR = col;
}
