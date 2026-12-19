extends RefCounted
const SHADER = preload("res://production/terrain.gdshader")
const SWATCH = ["ceramic","regolith","alloy","basalt","alloy","frost"]
static func material(key:String,meters:=5.,layers:=0.,road:=false) -> ShaderMaterial:
	var skin := ShaderMaterial.new()
	skin.shader = SHADER
	var files := ["base","n","orm"]
	var uniforms := ["paint","relief","response"]
	for i in 3:
		skin.set_shader_parameter(uniforms[i],load("res://production/%s_%s.png"%[key,files[i]]))
	skin.set_shader_parameter("meters",meters)
	skin.set_shader_parameter("geology",layers)
	skin.set_shader_parameter("is_road",1. if road else 0.)
	skin.set_shader_parameter("exposure",{"frost":.68,"ceramic":.54,"alloy":.83}.get(key,1.))
	return skin

static func outcrop(b,p:Vector3,r:float,h:float,seed_code:int,col:Color,ice:bool,detail:=true) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_code
	var slices := 9 if detail else 6
	var polygon := PackedVector3Array()
	var phase := rng.randf_range(0.,TAU)
	var shear := Vector3(rng.randf_range(-.2,.2),0,rng.randf_range(-.12,.12))
	for i in slices:
		var a := TAU*float(i)/slices+phase
		polygon.append(Vector3(cos(a),0,sin(a)*.84)*r*rng.randf_range(.86,1.1))
	var levels := [-.22,.11,.45,.47,.72,.94,1.] if detail else [-.17,.5,.98]
	var radii := [1.2,1.,.9,.805,.78,.65,.57] if detail else [1.01,.84,.51]
	var previous := PackedVector3Array()
	for j in levels.size():
		var ring := PackedVector3Array()
		var y:float = levels[j]
		var value:float = radii[j]
		var tone := col.lightened(.065*j/levels.size())
		if j==3: tone = col.darkened(.26)
		if ice and j>=levels.size()-2: tone = Color("dae8ed")
		for i in slices:
			var delta := polygon[i]
			var vertex := p+delta*value+shear*y*r+Vector3.UP*(h*y+delta.x*.105+delta.z*.077)
			ring.append(vertex)
		for i in slices:
			var k := (i+1)%slices
			if j>0:
				var outward := polygon[i]+polygon[k]
				b.quad(previous[i],previous[k],ring[k],ring[i],tone.darkened(.018*(i%3)),outward)
			if j==levels.size()-1:
				b.triangle(ring[i],ring[k],p+shear*r+Vector3.UP*h,tone.lightened(.07),Vector3.UP)
		previous = ring

static func road_dress(b,zone:int,meters:float) -> void:
	var rust := Color("99482f")
	var dusk := Color("30384d")
	var bright := Color("e4d9c6")
	for j in range(42,int(meters)-28,74):
		var s := 1. if j%4==2 else -1.
		if zone==2: s = 1.
		var o := Vector3(s*13.,0,-j)
		match zone:
			1,2,4:
				for offset in [-2.,2.]:
					var q := o+Vector3(offset,0,0)
					b.beam(q,q+Vector3(offset*.62,10,0),.67,dusk)
					b.beam(q+Vector3(offset*.62,10,0),q+Vector3(offset*.62,12,0),.69,bright)
				b.box(o+Vector3(0,8,0),Vector3(7.8,1.1,1.1),rust if zone==1 else bright)
				b.box(o+Vector3(0,8,.59),Vector3(6.5,.19,.12),Color("ff922d"))
				if j+74<meters-28 and zone==2:
					for rail in [-1.4,1.4]:
						b.box(o+Vector3(rail,8.95,-37),Vector3(.33,.4,74),dusk)
					for index in 25:
						b.box(o+Vector3(0,8.58,-index*2.96),Vector3(4.61,.18,.29),bright)
			3:
				for side in [-1.,1.]:
					var foot := Vector3(side*8,0,-j)
					b.beam(foot,foot+Vector3.UP*8.,1.1,dusk)
					b.box(foot+Vector3.UP*5.,Vector3(1.18,.68,1.18),Color("ffc780"))
				b.box(Vector3(0,8,-j),Vector3(19,1,2),dusk)
			5:
				b.box(o+Vector3.UP*3.,Vector3(.19,6,.18),bright)
				b.box(o+Vector3(s*1.4,5,0),Vector3(2.91,1.21,.12),Color("ed4934"))
