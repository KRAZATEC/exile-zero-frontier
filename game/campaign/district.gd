extends Node3D
const Batch = preload("res://world/batch.gd")
const Suit = preload("res://actors/player/suit.gd")
const INK := Color("162437")
const BLUE := Color("3b5567")
const GOLD := Color("ffac42")
const MILK := Color("ecede1")
const LIT := Color("63fff1")
const RED := Color("e34937")
const KITS := ["d3dedb","c66336","535482","403b54","457f78","acccdf"]
var arcade:Node3D
var architecture := preload("res://harbor/architecture.gd").new()
var art := preload("res://campaign/landmarks.gd").new()
var zone := 0
var b
var book
var sun := DirectionalLight3D.new()
var env := Environment.new()
const Strata = preload("res://production/strata.gd")
var skin := ShaderMaterial.new()
var tide := ShaderMaterial.new()
var cache:Node3D
var cuts := {}
var gifts := {}
var residents := []
var distant := []
var work_lamps := []
var guide := Node3D.new()
var bot := Node3D.new()
var eye: MeshInstance3D
var water := Node3D.new()
var circuit := Node3D.new()
var box_color:Color
var flakes := CPUParticles3D.new()
var frost_ladder:Node3D
func build(region:int,story,shared:Sky=null) -> void:
	add_child(water)
	add_child(bot)
	book = story
	zone = region
	box_color = Color(KITS[zone])
	_lighting(shared)
	b = Batch.new(self,"Station")
	_ground()
	architecture.begin(self)
	_skyline()
	if zone==0: _haven()
	else: _field()
	architecture.finish()
	art.build(self)
	if zone==2:
		arcade = preload("res://interval/arcade.gd").new()
		add_child(arcade)
		arcade.build(self)
	skin = Strata.material("ceramic" if zone==0 else "alloy",4.)
	b.finish(skin)
	_glow(guide,0.,.95,1.07,GOLD)
	add_child(guide)
	add_child(circuit)
	for s in [-1.,1.]:
		var band := Batch.new(circuit,"Awake")
		for i in 24:
			band.box(Vector3(s*3.,.069,-i*2.4),Vector3(.11,.036,1.5),LIT)
		band.finish(_bright(LIT),false)
	circuit.visible = book.done([1,2,3,5,7,9][zone]) or (book.has("3.pump") or book.has("service")) and zone==2
var sky_paint := ShaderMaterial.new()
var last_sky := -1.
var haze:Color
func _exit_tree() -> void:
	if sky_paint.shader: sky_paint.set_shader_parameter("dusk",0.)
func _lighting(shared:Sky) -> void:
	env.background_mode = Environment.BG_SKY
	if shared and shared.sky_material is ShaderMaterial:
		env.sky = shared
		sky_paint = shared.sky_material
	else:
		sky_paint.shader = preload("res://world/sky.gdshader")
		env.sky = Sky.new()
		env.sky.sky_material = sky_paint
		env.sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a0c6ea")
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 4.8
	env.tonemap_exposure = .88 if zone==5 else 1.18
	env.fog_light_color = [Color("9dc0c6"),Color("efad79"),Color("9593bb"),Color("413858"),Color("8dbbbb"),Color("caecff")][zone]
	haze = env.fog_light_color
	env.fog_sky_affect = .16
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	add_child(sun)
	sun.light_color = Color("ffe0b5")
	sun.shadow_enabled = not OS.has_feature("mobile")
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1 = .29
	sun.directional_shadow_max_distance = 100.
	sun.shadow_bias = .035
	add_child(flakes)
	flakes.amount = 240 if OS.has_feature("mobile") else 630
	flakes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	flakes.emission_box_extents = Vector3(10,4,10)
	flakes.lifetime = 1.6
	flakes.gravity = Vector3(4,-11,0) if zone!=1 else Vector3(8,0,1)
	flakes.mesh = BoxMesh.new()
	flakes.mesh.size = Vector3(.017,.26,.017) if zone in [0,2] else Vector3.ONE*.065
	flakes.mesh.material = _bright(Color("ffbd72") if zone==1 else MILK)
	flakes.emitting = false
	weather(650.,0.,global_position)
func weather(time:float,front:float,at:Vector3) -> void:
	art.tick(time)
	if tide.shader: tide.set_shader_parameter("clock",time)
	if skin.shader: skin.set_shader_parameter("wet",front if zone in [0,2,4] else 0.)
	var daylight := maxf(.18,sin(time*TAU/2160.))
	architecture.update(daylight,front,circuit.visible)
	sun.rotation = Vector3(-.75,time*TAU/2160.+.6,0.)
	sun.light_energy = 0. if zone==3 else daylight*(.94-front*.46)
	env.ambient_light_energy = .42+daylight*.22
	var night := 1.-smoothstep(.18,.76,daylight)
	var phase := snappedf(night,.025)
	if phase!=last_sky:
		sky_paint.set_shader_parameter("dusk",phase)
		last_sky = phase
	sun.light_color = Color("ffe0b5").lerp(Color("96bffa"),night)
	env.ambient_light_color = Color("a0c6ea").lerp(Color("829dcc"),night)
	env.fog_light_color = haze.lerp(Color("343b60"),night*.86)
	env.background_energy_multiplier = maxf(.61,daylight)*(1.-front*.35)
	env.fog_density = (.027 if zone==3 else .005)+front*.026
	flakes.global_position = at+Vector3.UP*4.
	flakes.emitting = front>.15 and zone not in [3,4]
func _bright(color:Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	return mat
func _glow(root:Node3D,y:float,r1:float,r2:float,tint:Color) -> void:
	var ring := Batch.new(root,"Beacon")
	ring.ring(Vector3.UP*(y+.095),r1,r2,tint,48)
	ring.finish(_bright(tint),false)
func salvage(at:Vector3,part:String) -> void:
	cache = Node3D.new()
	add_child(cache)
	cache.position = at
	var box := Batch.new(cache,"Cargo")
	box.box(Vector3.UP*.4,Vector3(1.15,.76,.85),INK)
	box.box(Vector3.UP*.77,Vector3(1.21,.14,.91),GOLD)
	for side in [-1.,1.]:
		box.box(Vector3(.42*side,.42,0),Vector3(.1,.86,.9),MILK)
	box.box(Vector3(0,.47,.45),Vector3(.43,.09,.06),LIT)
	box.finish()
	var tag := Label3D.new()
	tag.text = part.to_upper()+"   /   02"
	tag.position.y = 1.58
	tag.font_size = 45
	tag.outline_size = 9
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	cache.add_child(tag)

func sign_at(title:String,p:Vector3,scale_m:=.012) -> void:
	var tag := Label3D.new()
	tag.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	tag.font_size = 46
	tag.pixel_size = scale_m
	tag.text = title
	tag.outline_size = 8
	tag.modulate = MILK
	tag.position = p
	tag.double_sided = true
	add_child(tag)
func _ground() -> void:
	if zone==0:
		b.ring(Vector3.UP*.019,.01,27.,MILK,80)
		for i in [5.,14.,22.,26.]:
			b.ring(Vector3.UP*.04,i,i+.18,BLUE,80)
	else:
		b.box(Vector3(0,-.096,-29),Vector3(19,.23,68),BLUE)
		for i in range(-2,29):
			b.box(Vector3(0,.03,-2.*i),Vector3(18.5,.024,1.955),box_color)
		for side in [-1,1]:
			for i in 15:
				b.box(Vector3(side*8,.06,-4*i),Vector3(.23,.022,2.),GOLD)
	b.ring(Vector3.UP*.07,3.35,3.52,GOLD,48)
func _skyline() -> void:
	for side in [-1.,1.]:
		for k in 12:
			if zone in [1,3,5] and k%4!=1: continue
			var height := 9.+fposmod(k*37.+zone*9.,26.)
			if zone==0 and book.d.ending=="Ridge": height += 16.
			var p := Vector3(side*(31.+k%3*6.),0,20-k*9)
			architecture.tower(b,p,height,k,box_color.darkened(.22),zone==0 and book.d.ending=="Quay")
func _bay(p:Vector3,title:String,accent:Color) -> void:
	for side in [-1,1]:
		var q := p+Vector3(4*side,0,0)
		b.box(q+Vector3.UP*2.,Vector3(.49,4,.67),INK,Basis.IDENTITY,true)
		b.box(q+Vector3.UP*1.,Vector3(.55,.52,.72),accent)
		b.beam(q+Vector3.UP*2.7,q+Vector3(-side*1.4,4,0),.22,BLUE)
	b.box(p+Vector3(0,4,-1.45),Vector3(9,.36,4.6),accent,Basis.IDENTITY,true)
	b.box(p+Vector3(0,3.56,.06),Vector3(7.55,.8,.52),INK,Basis.IDENTITY,true)
	b.box(p+Vector3(0,3.98,.86),Vector3(8.82,.08,.08),MILK)
	sign_at(title,p+Vector3(0,3.56,.35),.0095)
func console(p:Vector3,accent:Color) -> void:
	b.box(p+Vector3.UP*.56,Vector3(1.12,1.12,.57),INK,Basis.IDENTITY,true)
	b.box(p+Vector3.UP*1.1,Vector3(1.22,.14,.66),MILK)
	b.box(p+Vector3(0,1.43,0),Vector3(.98,.48,.17),BLUE)
	b.box(p+Vector3(0,1.43,.09),Vector3(.81,.32,.02),accent)
	for i in 4:
		b.box(p+Vector3(i*.17-.26,.74,.3),Vector3(.06,.36,.04),accent)
func person(p:Vector3,palette:String):
	var suit := Suit.new()
	add_child(suit)
	suit.position = p
	suit.rotation.y = PI
	suit.set_palette(palette)
	var role:String = {"tide":"Sela","night":"Olan","haven":"Jun","ember":"Nima"}.get(palette,"Crew")
	var workshop = preload("res://production/outfit.gd")
	workshop.specialist(suit,role)
	if zone==0:
		var id := ["Olan","Sela","Jun","Nima"].find(role)
		workshop.face(suit,(id+1)%4,id)
		sign_at(role.to_upper(),p+Vector3.UP*2.25,.006)
	residents.append(suit)
	var distant_actor := Node3D.new()
	add_child(distant_actor)
	var proxy := Batch.new(distant_actor,"FarSuit")
	var shell:Color = {"night":Color("493c66"),"haven":MILK,"tide":Color("547da6"),"ember":Color("b53821")}.get(palette,MILK)
	proxy.box(Vector3(0,1.19,0),Vector3(.49,.6,.38),shell)
	proxy.box(Vector3(0,1.19,.23),Vector3(.42,.53,.19),INK)
	proxy.box(Vector3(0,1.67,0),Vector3(.4,.39,.39),shell)
	proxy.box(Vector3(0,1.67,-.13),Vector3(.42,.27,.24),INK)
	proxy.box(Vector3(0,1.34,-.2),Vector3(.21,.088,.065),LIT)
	for s in [-1,1]:
		proxy.box(Vector3(s*.145,.5,0),Vector3(.211,.9,.26),shell)
		proxy.box(Vector3(s*.145,.16,-.04),Vector3(.23,.26,.35),INK)
		proxy.box(Vector3(s*.32,1.09,0),Vector3(.16,.65,.24),shell)
		proxy.box(Vector3(s*.32,1.32,0),Vector3(.17,.08,.25),GOLD)
	proxy.beam(Vector3(-.24,1.29,.24),Vector3(-.24,1.98,.24),.025,BLUE)
	match role:
		"Sela":
			proxy.box(Vector3(.32,.94,-.17),Vector3(.16,.2,.18),Color("e58b56"))
			proxy.box(Vector3(0,1.67,0),Vector3(.51,.14,.15),LIT)
		"Olan":
			proxy.box(Vector3(0,1.89,-.12),Vector3(.3,.14,.19),GOLD)
			proxy.box(Vector3(0,1.89,-.22),Vector3(.22,.08,.04),Color("fff0b4"))
			for s in [-1.,1.]: proxy.beam(Vector3(s*.22,1.77,0),Vector3(s*.13,1.98,0),.05,GOLD)
		"Jun":
			proxy.box(Vector3(0,.88,0),Vector3(.63,.52,.46),Color("c7943f"))
			proxy.box(Vector3(0,.68,0),Vector3(.67,.12,.5),GOLD)
		"Nima":
			for s in [-1.,1.]: proxy.beam(Vector3(s*.21,1.65,0),Vector3(s*.25,2.12+.13*s,0),.046,INK)
	proxy.finish(null,false)
	distant_actor.hide()
	distant.append(distant_actor)
	return suit

func update_people(at:Vector3) -> void:
	for index in residents.size():
		var suit = residents[index]
		var far = distant[index]
		var limit := (10. if OS.has_feature("mobile") else 21.)+(1.5 if suit.visible else 0.)
		var close:bool = suit.global_position.distance_squared_to(at)<limit*limit
		suit.visible = close and not suit.has_meta("boarded")
		far.visible = not close and not suit.has_meta("boarded")
		if far.visible: far.transform = suit.transform
	var active_lamp := clampi(roundi((-to_local(at).z-11.)/18.),0,2)
	for i in work_lamps.size():
		work_lamps[i].visible = active_lamp==i and at.distance_to(work_lamps[i].global_position)<16.
func _haven() -> void:
	var names := ["01   SERVICE","02   DISPATCH","03   SELA","04   OLAN","05   CLINIC","06   RADIO"]
	for i in 6:
		var p := Vector3((-1 if i%2==0 else 1)*(14 if i<4 else 8),0,-floori(i*.5)*9.-3)
		var awake:bool = book.done([1,2,3,6,8,10][i])
		_bay(p,names[i] if awake else "STANDBY   /   0"+str(i+1),GOLD if awake else BLUE)
		console(p+Vector3.FORWARD*1.3,LIT if awake else BLUE)
		if awake:
			for j in 3:
				var panel := p+Vector3(-2.65+j*2.65,4.62,-1.51)
				var tilt := Basis(Vector3.RIGHT,.24)
				b.box(panel,Vector3(2.52,.13,3.12),INK,tilt)
				for k in 5:
					b.box(panel+tilt*Vector3(0,.079,(k-2)*.59),Vector3(2.39,.04,.53),BLUE,tilt)
				b.box(panel+Vector3(0,-.29,0),Vector3(.36,.45,1.18),MILK)
			for j in 6:
				b.box(p+Vector3(-3.3+j*.29,4.14,.85),Vector3(.19,.09,.11),LIT if j<=i else INK)
		if i>=2 and book.done([1,2,3,5,8,10][i]):
			preload("res://dawn/voices.gd").gift(self,[1,2,3,5,8,10][i],p)
			person(p+Vector3(1.6,0,.4),["","","tide","night","haven","ember"][i])
			b.box(p+Vector3(.71,1.18,-1.25),Vector3(.2,.3,.2),RED)
	b.box(Vector3(9,.5,1),Vector3(3,1,1),MILK,Basis.IDENTITY,true)
	for i in 4:
		if book.done([3,5,8,10][i]) or book.done(13): b.box(Vector3(8+i*.68,1.09,1),Vector3(.41,.12,.4),GOLD)
	_bay(Vector3(0,0,-26),"HAVEN   /   "+(book.d.ending.to_upper() if book.d.ending!="" else "NACRE"),GOLD)
	console(Vector3(0,0,-13),LIT)
	for s in [-1,1]:
		b.beam(Vector3(s*1.3,4,-26),Vector3(s*3,13,-26),.56,MILK)
		b.beam(Vector3(s*3,13,-26),Vector3(s*3,16,-26),.61,GOLD)
func landing_lights() -> void:
	# Catenary cables stay above the rover and clear of the station sign.
	var accent:Color = [MILK,GOLD,LIT,RED,BLUE,GOLD][zone]
	for s in [-1.,1.]:
		var root := Vector3(4*s,4.16,-6)
		b.beam(root,root+Vector3.UP*2.04,.13,INK)
		for i in 3:
			b.box(root+Vector3(0,1.48+i*.22,0),Vector3(.23,.11,.23),LIT if i==2 else accent)
		var last := root+Vector3.UP*1.2
		for i in range(1,13):
			var t := i/12.
			var joint := root+Vector3(-s*4.*t,1.2-.66*t*(2.-t),0)
			b.beam(last,joint,.044,INK)
			if i%3==1:
				b.box(joint+Vector3.DOWN*.09,Vector3(.12,.23,.13),INK)
				b.box(joint+Vector3.DOWN*.22,Vector3(.15,.13,.15),MILK if i==7 else accent)
			last = joint
		for i in zone:
			b.box(root+Vector3(-s*.08,-2.86+i*.18,.36),Vector3(.36,.074,.07),LIT)
func _field() -> void:
	landing_lights()
	_bay(Vector3(0,0,-6),"0%d    /    "%zone+book.ZONES[zone].to_upper(),GOLD)
	for side in [-1,1]:
		for i in 6:
			if zone in [1,5] and i%3!=2: continue
			if zone==4 and side<0: continue
			var p := Vector3(side*14,0,-10-i*9)
			architecture.frontage(b,p,i,side,box_color.darkened(.15))
	for p in [Vector3(-6,0,-15),Vector3(5,0,-28),Vector3(-6,0,-33),Vector3(0,0,-44),Vector3(0,0,-52)]:
		console(p,LIT)
	if zone in [2,4]:
		_bay(Vector3(0,0,-18),"EMERGENCY   /   11",RED)
		b.box(Vector3(0,.78,-16),Vector3(3,1.56,2.2),BLUE,Basis.IDENTITY,true)
		b.ring(Vector3(0,1.59,-16),.6,1.,GOLD,36)
		console(Vector3(-3,0,-9),GOLD)
		sign_at("WIRED   /   LINK",Vector3(-3,2,-9))
		var flood := Batch.new(water,"Tide")
		for s in [-1,1]:
			flood.box(Vector3(s*18.,.39 if zone==4 else -.2,-32),Vector3(17,.6,60 if zone==4 else 56),Color("258595"))
		tide.shader = preload("res://production/brine.gdshader")
		flood.finish(tide,false)
		water.position.y = -.45 if (book.has("3.pump") or book.has("service")) and zone==2 or book.done(7) and zone==4 else 0.
	if zone in [2,3]:
		_bay(Vector3(0,0,-37),"BYPASS   /   03",LIT)
		for s in [-1,1]:
			b.box(Vector3(s*6,1.6,-37.8),Vector3(8.8,3.2,1.6),BLUE,Basis.IDENTITY,true)
		for i in 3:
			var key := "cut%d"%(i+1)
			if book.has("%d.%s"%[3 if zone==2 else 5,key]): continue
			cuts[key] = preload("res://production/pocket.gd").plug(self,i,book.d.seed+zone)
		for side in [-1,1]:
			var post := Vector3(1.78*side,1.6,-36.94)
			b.box(post,Vector3(.32,3.2,.25),GOLD)
			for j in 7:
				b.box(post+Vector3(0.,j*.42-1.3,.133),Vector3(.33,.16,.02),INK,Basis(Vector3.BACK,.35))
		b.box(Vector3(0,3.27,-37.8),Vector3(3.9,.22,1.75),BLUE,Basis.IDENTITY,true)
		if zone==3:
			var shell := preload("res://production/pocket.gd").new()
			add_child(shell)
			shell.start(book.d.seed,book.d.revision)
			b.box(Vector3(0,8,-35),Vector3(51,1,74),INK,Basis.IDENTITY,true)
			for i in 11:
				b.box(Vector3(0,7,-5-i*6),Vector3(23,.35,.42),GOLD)
		else:
			_inspector()
	if zone==1:
		console(Vector3(0,0,-17),GOLD)
		for s in [-1,1]:
			b.beam(Vector3(s*3,0,-20),Vector3(s,23,-20),.57,MILK)
		for i in 8: b.ring(Vector3(0,i*2+8,-20),2.5,3.,RED,32)
		b.box(Vector3(0,24,-20),Vector3(11,.76,1.3),GOLD)
	if zone==5:
		b.box(Vector3(0,2,-30),Vector3(7,4,10),BLUE,Basis.IDENTITY,true)
		frost_ladder = Node3D.new()
		add_child(frost_ladder)
		frost_ladder.position = Vector3(0,0,-25)
		frost_ladder.set_meta("traversal","ladder")
		frost_ladder.set_meta("rise",4.)
		frost_ladder.set_meta("approach",2.5)
		for s in [-1.,1.]:
			b.box(Vector3(s*.49,2.37,-24.84),Vector3(.11,4.74,.13),RED)
			b.box(Vector3(s*.49,4.72,-25.21),Vector3(.11,.11,.86),RED)
			for n in 4: b.box(Vector3(s*.49,4.15+n*.145,-24.84),Vector3(.12,.061,.14),MILK)
		for i in range(1,14):
			b.box(Vector3(0,i*.30,-24.82),Vector3(.98,.066,.105),MILK)
			for s in [-1.,1.]:
				b.box(Vector3(.25*s,i*.30,-24.82),Vector3(.13,.068,.108),INK)
		b.ring(Vector3(0,.028,-24),.57,.62,GOLD,36,4)
		b.ring(Vector3(0,4.028,-25.8),.57,.62,GOLD,36,4)
		console(Vector3(0,4,-33),GOLD)
		for i in 6: b.box(Vector3(2,5+i*2,-33),Vector3(.62,2,.62),RED if i%2 else MILK)
	for i in 3:
		var light := OmniLight3D.new()
		light.position = Vector3(-1,3,-11-i*18)
		light.light_color = Color("ffbd79") if i%2==0 else LIT
		light.omni_range = 12.
		light.light_energy = 2.
		work_lamps.append(light)
		add_child(light)
func _inspector() -> void:
	var machine := Batch.new(bot,"Inspector")
	machine.box(Vector3.ZERO,Vector3(1.65,.89,1.14),GOLD)
	machine.box(Vector3(0,0,.6),Vector3(1.14,.54,.1),INK)
	for s in [-1,1]:
		machine.box(Vector3(s*.89,.05,0),Vector3(.29,1.23,.92),BLUE)
		machine.beam(Vector3(s*.76,0,0),Vector3(s*1.21,-1.28,0),.19,INK)
	machine.finish()
	var iris := Batch.new(bot,"Iris")
	iris.box(Vector3(0,0,.69),Vector3(.75,.2,.07),LIT)
	eye = iris.finish(_bright(LIT))
	console(Vector3(-6,0,-20),GOLD)
	sign_at("SERVICE LIGHT",Vector3(-6,2.1,-20))
