extends RefCounted
const Batch = preload("res://world/batch.gd")
const IRON = Color("283448")
const RUST = Color("b75731")
const GOLD = Color("ffbd60")
const ICE = Color("7beafc")
static func sign_at(room,text:String,p:Vector3,size:int,color:Color) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = size
	label.pixel_size = .007
	label.position = p
	label.modulate = color
	room.add_child(label)
static func contact(room,sole:Vector3) -> void:
	var panels:ShaderMaterial = room.get_meta("panels")
	panels.set_shader_parameter("sole",sole)
	panels.set_shader_parameter("contact",1.)
static func build(room) -> SpotLight3D:
	var b := Batch.new(room,"Collar")
	var glow := Batch.new(room,"Beacon")
	var rng := RandomNumberGenerator.new()
	rng.seed = 8061
	b.box(Vector3(0,-.25,0),Vector3(24,.5,24),Color("425066"),Basis.IDENTITY,true)
	b.box(Vector3(0,8,0),Vector3(24,1,24),IRON,Basis.IDENTITY,true)
	for side in [-1,1]:
		b.box(Vector3(11.5*side,4,0),Vector3(1,8,24),IRON,Basis.IDENTITY,true)
		b.box(Vector3(0,4,11.5*side),Vector3(24,8,1),IRON,Basis.IDENTITY,true)
		for j in 24:
			for h in 4:
				var tone := IRON.lerp(Color("70556b"),rng.randf_range(.1,.8))
				var rock := Vector3(1.7,2.5,1.25)
				var rot := Basis(Vector3.BACK,rng.randf_range(-.25,.25))
				b.box(Vector3(11.1*side+rng.randf_range(-.25,.25),h*2+1,j-11.5),rock,tone,rot)
				b.box(Vector3(j-11.5,h*2+1,11.2*side),rock,tone,rot)
		for z in [-8,-3,2,6,10]:
			var x:float = side*9.5
			b.box(Vector3(x,3.6,z),Vector3(.5,7.5,.5),RUST,Basis.IDENTITY,true)
			b.beam(Vector3(x,4.2,z),Vector3(x*.68,7.4,z),.48,IRON)
			glow.box(Vector3(x*.96,2,z),Vector3(.07,2,.22),ICE)
			b.box(Vector3(0,7.2,z),Vector3(20,.5,.52),IRON)
		for x in [2.6,3.,3.6]:
			b.box(Vector3(x*side,6.75,0),Vector3(.33,.34,22),RUST)
		b.box(Vector3(6.24*side,3,4),Vector3(.48,6,2.65),RUST,Basis.IDENTITY,true)
		for h in 8:
			b.box(Vector3(6.24*side,h*.5+.2,5.34),Vector3(.48,.18,.05),IRON,Basis(Vector3.BACK,.4*side))
		glow.box(Vector3(5.97*side,2,5.06),Vector3(.05,4,.07),GOLD)
		for i in 34:
			glow.box(Vector3(8*side,.015,i*.5-8),Vector3(.085,.02,.27),ICE)
		for j in 17:
			b.box(Vector3(4.3*side,.005,j-8),Vector3(7.7,.008,.025),IRON)
		for j in 9:
			glow.box(Vector3(.25+.57*side,.019,5.15+j*.46),Vector3(.065,.018,.29),GOLD)
	b.box(Vector3(0,5.75,4),Vector3(12.6,3.5,2.3),IRON,Basis.IDENTITY,true)
	glow.box(Vector3(0,4.08,5.17),Vector3(11.93,.045,.05),GOLD)
	sign_at(room,"03    /    BREAKLINE",Vector3(0,4.6,5.19),82,GOLD)
	sign_at(room,"RETURN    ›",Vector3(7.9,3.8,5.4),48,ICE)
	b.box(Vector3(0,1.35,-4.6),Vector3(2.4,2.7,1.12),IRON,Basis.IDENTITY,true)
	b.box(Vector3(0,1.34,-4),Vector3(2.21,2.51,.12),Color("467895"))
	glow.box(Vector3(0,1.67,-3.9),Vector3(1.74,.067,.08),ICE)
	sign_at(room,"OLAN   /   11",Vector3(0,2,-3.88),42,ICE)
	for j in 28:
		var x := rng.randf_range(-1.08,1.08)
		b.box(Vector3(x,2.57,-3.87),Vector3(.08,rng.randf_range(.22,.72),.09),Color("b7deeb"))
	for j in 5:
		glow.ring(Vector3(0,.02,-4),1.65+.14*j,1.69+.14*j,ICE,48,4)
	var panels := ShaderMaterial.new()
	panels.shader = preload("res://resonance/anodized.gdshader")
	panels.set_shader_parameter("trim",Color("5c8ab7"))
	room.set_meta("panels",panels)
	b.finish(panels)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	glow.finish(material,false)
	for p in [Vector3(0,3,-2),Vector3(-4,3,7),Vector3(4,3,7),Vector3(0,5,9)]:
		var light := OmniLight3D.new()
		light.position = p
		light.omni_range = 10.
		light.light_energy = 3.
		light.light_color = ICE if p.z<0 or p.z>8 else Color("ffcb94")
		room.add_child(light)
	var cone := SpotLight3D.new()
	cone.spot_range = 6.
	cone.spot_angle = 37.
	cone.light_energy = 2.
	room.add_child(cone)
	return cone

