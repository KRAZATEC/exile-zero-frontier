shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D paint : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : repeat_enable, filter_linear_mipmap;
uniform sampler2D response : repeat_enable, filter_linear_mipmap;
uniform float meters = 5.0;
uniform float exposure = 1.0;
uniform float wet : hint_range(0.0,1.0) = 0.0;
uniform float geology = 0.0;
uniform float is_road = 0.0;
uniform vec4 route = vec4(0.);
uniform float metal = 0.;
varying vec3 p;
varying vec3 n;
varying vec3 tint;
void vertex() {
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	tint=COLOR.rgb;
}
void fragment() {
	vec3 w=abs(n);
	vec2 uv=w.y>max(w.x,w.z)?p.xz:(w.x>w.z?p.zy:p.xy);
	uv/=meters;
	vec3 orm=texture(response,uv).rgb;
	vec3 color=texture(paint,uv).rgb;
	vec3 bump=texture(relief,uv).rgb*2.-1.;
	float band=sin(p.y*.79+p.x*.045+p.z*.063+.31*sin(p.x*.13));
	float stripe=smoothstep(.58,.65,band)*.14+smoothstep(-.83,-.79,band)*.08;
	float tone=1.+geology*(stripe-.08);
	float track=1.-smoothstep(1.65,3.25,abs(p.x)+.12*sin(p.z*.49));
	tone *= 1.-track*is_road*.15;
	if (is_road>.5 && route.w>0.) {
		float d=-p.z;
		float center=abs(p.x);
		float trunk=max(center,max(-d,d-route.w)+4.8);
		float turn=max(abs(center-route.x),max(d-route.y,route.z-d)+4.8);
		float link=max(min(abs(d-route.y),abs(d-route.z)),center-route.x+4.8);
		float across=min(trunk,min(turn,link));
		float along=link<min(turn,trunk)?p.x:p.z;
		float grain=texture(paint,p.xz*.085).r;
		float asphalt=1.-smoothstep(4.2,5.2,across+.55*grain);
		float edge=1.-smoothstep(.04,.105,abs(across-3.83));
		float tar=1.-smoothstep(.04,.11,abs(fract(along*.204)-.5)*5.);
		float rut=1.-smoothstep(.12,.36,abs(across-1.02));
		tone*=1.-asphalt*(.17+.28*metal+.05*tar+.17*rut);
		tone+=edge*.36*(.64+grain);
	}
	float rain=wet*max(0.,n.y);
	ALBEDO=clamp(tint*exposure*color*(1.12-.24*rain)*tone,vec3(.004),vec3(.92));
	AO=orm.r;
	ROUGHNESS=clamp(orm.g-.35*rain,.18,.97);
	METALLIC=orm.b;
	vec3 axis=w.y>.8?vec3(0.,0.,1.):vec3(0.,1.,0.);
	vec3 tangent=normalize(cross(axis,n));
	vec3 bitangent=cross(n,tangent);
	vec3 perturbed=normalize(n+.43*(tangent*bump.x+bitangent*bump.y));
	NORMAL=normalize(mat3(VIEW_MATRIX)*perturbed);
}
