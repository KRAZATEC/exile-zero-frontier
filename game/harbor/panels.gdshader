shader_type spatial;
varying vec3 pos;
varying vec3 norm;
uniform float night = 0.0;
uniform float rain = 0.0;
uniform vec3 trim : source_color;
uniform float restored = 0.0;
void vertex(){
	pos=VERTEX;
	norm=NORMAL;
}
float noise2(vec2 p){
	vec3 q=fract(vec3(p.xyx)*vec3(.1031,.11369,.13787));
	q+=dot(q,q.yzx+19.19);
	return fract((q.x+q.y)*q.z);
}
void fragment(){
	vec2 uv=vec2(abs(norm.x)>.5?pos.z:pos.x,pos.y);
	vec2 tile=floor(uv*vec2(1.,.333333));
	vec2 f=fract(uv*vec2(1.,.333333));
	float id=noise2(tile);
	float patina=noise2(floor(uv*vec2(32.,2.)));
	float grit=noise2(floor(uv*95.));
	float edge=min(f.x,1.-f.x);
	float seam=smoothstep(.004,.022,edge)*smoothstep(.003,.012,min(f.y,1.-f.y));
	float sill=step(.39,f.y)*step(f.y,.76);
	float pane=sill*step(.065,edge);
	float lit=step(.64-restored*.26,id);
	float bolt=1.-smoothstep(.012,.027,length(vec2(edge-.061,abs(f.y-.5)*3.-1.41)));
	vec3 wall=COLOR.rgb*(.69+.25*id+.08*grit-.11*patina)*mix(.47,1.,seam);
	wall=mix(wall,trim,step(.17,f.y)*step(f.y,.22));
	wall=mix(wall,vec3(.052,.063,.078),bolt);
	vec3 glass=mix(vec3(.015,.045,.074),vec3(.08,.18,.23),f.y+id*.22);
	glass+=vec3(.065)*step(.81,fract(f.y*19.))*step(.5,id);
	ALBEDO=mix(wall,glass,pane);
	EMISSION=vec3(1.,.61,.24)*pane*lit*(.06+.91*night)*(.66+id*.34);
	ROUGHNESS=mix(.64-.26*rain,.21,pane);
	METALLIC=.22;
}

