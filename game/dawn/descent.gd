extends Node3D
const Batch = preload("res://world/batch.gd")
const Route = preload("res://world/route.gd")
const INK := Color("0a1722")
const BASE := Color("172936")
const TRIM := Color("3b5364")
const BRASS := Color("f48942")
const ICE := Color("7af3de")
const LIGHT := Color("f2f1da")
const TIMES := [0.,3.7,7.4,11.,14.,19.,24.,29.,35.,40.,45.,50.]
const LINES := ["[ Metallic tap ]","IRI   ATLAS, is that the hull?","ATLAS   No. It's coming from below.","[ Metallic tap   /   eleven seconds later ]","ATLAS   Haven has power for one more transmission.","IRI   Show me the west pass.","ATLAS   Follow the lamps to the broken fork.","IRI   Any replies from Echo?","ATLAS   The city went silent nine days ago.","IRI   Someone is still counting.","ATLAS   The emergency module is at Relay 07.","IRI   Let's give them a light to follow."]
var previous := -1
var shutters:Array[Node3D] = []
var deck := Node3D.new()
var readout:Label3D
var raster := Node3D.new()
var dust := CPUParticles3D.new()
var hull := Node3D.new()
func paint() -> StandardMaterial3D:
	var surface := StandardMaterial3D.new()
	surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	surface.vertex_color_use_as_albedo = true
	surface.vertex_color_is_srgb = true
	return surface
func inscription(parent:Node3D,pos:Vector3,line:String,tone:Color,factor:float) -> Label3D:
	var tag := Label3D.new()
	tag.pixel_size = factor
	tag.font_size = 44
	tag.outline_size = 0
	tag.text = line
	tag.modulate = tone
	tag.position = pos
	parent.add_child(tag)
	return tag
func _ready() -> void:
	add_child(deck)
	add_child(hull)
	var b := Batch.new(deck,"Portal")
	var panel := paint()
	for side in [-1.,1.]:
		var shutter := Node3D.new()
		shutters.append(shutter)
		deck.add_child(shutter)
		var slats := Batch.new(shutter,"Portal")
		slats.box(Vector3(side*.94,0,-1.4),Vector3(1.89,2.12,.05),INK)
		for j in 12:
			var p := Vector3(side*.94,j*.16-.88,-1.358)
			slats.box(p,Vector3(1.83,.146,.052),BASE)
			slats.box(p+Vector3.UP*.045,Vector3(1.79,.008,.06),TRIM)
		slats.box(Vector3(side*.04,0,-1.305),Vector3(.08,2,.056),INK)
		for j in 7:
			slats.box(Vector3(side*.051,.16*j-.48,-1.27),Vector3(.009,.066,.015),BRASS)
		slats.finish(panel,false)
		b.beam(Vector3(side*.72,.83,-1.04),Vector3(side*1.16,-.82,-.98),.15,INK)
		b.beam(Vector3(side*.79,.83,-1.005),Vector3(side*1.23,-.82,-.95),.045,TRIM)
		for j in 9:
			var p := Vector3(side*(.81+.027*j),.47-.1*j,-.925)
			b.box(p,Vector3(.046,.014,.02),ICE if j<6 else BRASS)
	b.box(Vector3(0,.685,-1.),Vector3(3.4,.31,.15),INK)
	b.box(Vector3(0,.54,-.941),Vector3(1.53,.021,.018),TRIM)
	b.box(Vector3(0,-.67,-.83),Vector3(3.6,.65,.22),INK)
	b.box(Vector3(0,-.34,-.83),Vector3(2.4,.081,.186),TRIM)
	b.box(Vector3(0,-.317,-.78),Vector3(2.3,.061,.15),BASE)
	for j in 44:
		var x := -.86+j*.04
		b.box(Vector3(x,-.313,-.695),Vector3(.019,.017,.012),BRASS if j%9==0 else ICE.darkened(.58))
	b.finish(panel,false)
	inscription(deck,Vector3(-.52,.42,-.9),"N A C R E     /     0 7",ICE,.00052)
	inscription(deck,Vector3(.49,.42,-.9),"DESCENT     +09",LIGHT,.00052)
	readout = inscription(deck,Vector3(.51,-.237,-.84),"",ICE,.00055)
	inscription(deck,Vector3(-.52,-.237,-.84),"H A V E N     /     RX",BRASS,.00047)
	deck.add_child(raster)
	for i in 49:
		var trace := MeshInstance3D.new()
		trace.mesh = BoxMesh.new()
		trace.mesh.size = Vector3(.005,.006,.004)
		trace.position = Vector3((i-24)*.011,-.238,-.838)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = ICE
		trace.material_override = mat
		raster.add_child(trace)
	var frame := Batch.new(hull,"Portal")
	for s in [-1.,1.]:
		frame.box(Vector3(1.29*s,0,-1.08),Vector3(.5,2.6,.25),INK)
		frame.box(Vector3(1.04*s,0,-1.04),Vector3(.07,2.6,.17),TRIM)
		for j in 7: frame.box(Vector3(1.028*s,.15*j-.44,-.95),Vector3(.04,.06,.01),BRASS)
	frame.box(Vector3(0,.84,-1),Vector3(3,.53,.2),INK)
	frame.box(Vector3(0,-.86,-1),Vector3(3,.54,.2),INK)
	frame.finish(panel,false)
	dust.amount = 115
	dust.lifetime = 2.7
	dust.direction = Vector3.RIGHT
	dust.spread = 24.
	dust.initial_velocity_min = .36
	dust.initial_velocity_max = 1.6
	dust.gravity = Vector3.UP*.18
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(3,.35,1.5)
	dust.mesh = BoxMesh.new()
	dust.mesh.size = Vector3(.018,.014,.016)
	dust.color = Color("ffcf83")
	dust.emitting = false
	dust.local_coords = false
	add_child(dust)
func sample(t:float,host) -> void:
	var reduced:bool = host.preferences.reduced
	var cue := TIMES.bsearch(t,false)-1
	if cue!=previous and cue>=0:
		previous = cue
		host.front.caption = LINES[cue]
		if cue==3: host.sound.knock()
		elif cue>0: host.campaign.radio.read(LINES[cue])
	host.front.queue_redraw()
	var camera:Camera3D = host.shot
	var home := Route.point(Route.POINTS[0])
	var yaw:float = host.rig.yaw
	var pitch:float = host.rig.pitch
	var behind := home+Vector3.UP*1.56+Basis(Vector3.UP,yaw).x*.94+Basis.from_euler(Vector3(pitch,yaw,0.)).z*3.6
	var f := smoothstep(12.,35.,t)
	deck.visible = t<25.
	hull.visible = t>=35. and t<46. and not reduced
	dust.emitting = t>36. and t<47. and not reduced
	dust.global_position = home+Vector3.UP*.7
	if t<25.:
		var k := .62 if reduced else f
		camera.position = home+Vector3(-19.,56.,9.).lerp(Vector3(-4,12,-7),k)
		camera.look_at(Route.point(Route.POINTS[2])+Vector3.UP*6.)
		camera.fov = 64.
		for j in 2:
			shutters[j].position.x = (1. if j else -1.)*2.*(float(t>12.) if reduced else smoothstep(11.6,16.5,t))
		readout.text = "ALT   %03d m     /     %02d"%[camera.position.y,int(t)]
		var tap := minf(absf(t-.2),absf(t-11.2))
		for j in 49:
			raster.get_child(j).scale.y = 1.+(9.*absf(sin(j*2.7))*exp(-absf(j-24)*.13))*(1. if reduced else exp(-tap*2.7))
	elif t<35.:
		var k := .5 if reduced else smoothstep(25.,35.,t)
		camera.position = Route.point(Route.POINTS[2])+Vector3(-29.,20.,19.).lerp(Vector3(-20.,12.,12.),k)
		camera.look_at(Route.point(Route.POINTS[2])+Vector3.UP*7.)
		camera.fov = 53.
	else:
		var k := 1. if reduced else smoothstep(36.,53.,t)
		camera.position = (home+Vector3(-6,4.,-3.)).lerp(behind,k)
		camera.rotation = Vector3(lerpf(-.23,pitch,k),lerpf(yaw+.42,yaw,k),0)
		camera.fov = lerpf(60.,68.,k)
		hull.scale = Vector3.ONE*(1.+smoothstep(35.,44.,t)*1.5)
		hull.position.z = smoothstep(35.,44.,t)*.61
