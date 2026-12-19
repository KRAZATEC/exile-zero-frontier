shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform float clock = 0.;
uniform vec3 depth : source_color = vec3(.066,.25,.3);
varying vec3 p;
void vertex(){
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	VERTEX.y+=.027*sin(p.z*2.8+clock*1.8)+.021*cos(p.x*3.61-clock*1.6);
}
void fragment(){
	float near_edge=1.-smoothstep(.08,.5,abs(abs(p.x)-9.5));
	float wave=sin(p.z*2.4+clock*.8+sin(p.x*2.1+clock))+sin(p.x*4.3+clock*1.2)*.33;
	float rim=pow(1.-max(dot(VIEW,NORMAL),0.),3.);
	float foam=smoothstep(.76,1.24,wave)*near_edge;
	ALBEDO=mix(depth,vec3(.23,.56,.59),.21*wave+.56*rim+.21)+foam*.38;
	ROUGHNESS=.21+foam*.4;
	METALLIC=.31;
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(.07*wave,0.,.09*sin(p.z*3.1+clock)));
}
