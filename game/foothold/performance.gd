extends RefCounted
const Batch = preload("res://world/batch.gd")
const NAVY = Color("122434")
const SILVER = Color("a9c2c6")
const GOLD = Color("ffae42")
const AQUA = Color("68f9e6")
var tablet:Node3D
var light:Node3D
var level := 0.
var elapsed := 0.
var press := 0.
var reach := 0.
var high := false
func attach(actor) -> void:
	var body := Batch.new(actor,"Body")
	tablet = body.body
	tablet.name = "SurveySlate"
	body.box(Vector3.ZERO,Vector3(.39,.032,.235),NAVY)
	for side in [-1.,1.]:
		body.box(Vector3(.19*side,0,0),Vector3(.036,.052,.252),SILVER)
		body.box(Vector3(.19*side,0,.06),Vector3(.048,.06,.095),NAVY)
	body.box(Vector3(0,.018,0),Vector3(.33,.008,.19),Color("165766"))
	body.box(Vector3(.126,.024,.061),Vector3(.035,.008,.026),GOLD)
	body.finish(null,false)
	var leds := Batch.new(tablet,"Beacon")
	for i in 5:
		leds.box(Vector3(-.118+i*.022,.025,.018),Vector3(.013,.003,.017*(i+1)),AQUA)
	leds.ring(Vector3(.064,.026,-.019),.037,.04,AQUA,24,6)
	leds.box(Vector3(.064,.028,-.019),Vector3(.013,.004,.013),GOLD)
	leds.box(Vector3(-.06,.026,-.061),Vector3(.14,.004,.006),SILVER)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	leds.finish(material,false)
	var dot := Batch.new(tablet,"RunningLight")
	light = dot.body
	dot.box(Vector3.ZERO,Vector3(.01,.006,.025),AQUA)
	dot.finish(material,false)
	tablet.hide()
func reset() -> void:
	level = 0.
	reach = 0.
	press = 0.
	if is_instance_valid(tablet): tablet.hide()
func use_station(tall:bool) -> void:
	high = tall
	reach = .68
func remote(actor,dt:float,active:bool,returning:bool,scan:bool,reduced:bool) -> void:
	if not is_instance_valid(tablet): attach(actor)
	if active:
		actor.stride(0.,dt,false,true)
		elapsed += dt
		press = move_toward(press,1. if returning or scan else 0.,dt*6.)
	else:
		elapsed = 0.
		press = 0.
	level = move_toward(level,1. if active else 0.,dt*(10. if reduced else 3.8))
	tablet.visible = level>.06
	if not tablet.visible: return
	var w:float = smoothstep(0.,1.,level)
	var bob := 0. if reduced else .009*sin(elapsed*4.)
	tablet.position = Vector3(0,1.02+.19*w+bob,-.28-.12*w)
	tablet.rotation.x = -.42*w
	light.position = Vector3(.064+.028*sin(elapsed*4.),.028,-.019+.028*cos(elapsed*4.))
	for i in 2:
		var grip := Vector3((i*2.-1.)*.19,0,.06)
		if i==1: grip = grip.lerp(Vector3(.126,.047+.016*sin(elapsed*8.),.061),press)
		actor.hand(i,tablet.to_global(grip),w)
	actor.head.rotation.x -= .38*w
func gesture(actor,dt:float,reduced:bool) -> void:
	if reach<=0.: return
	reach = maxf(0.,reach-dt)
	var t := 1.-reach/.68
	var w:float = smoothstep(.0,.38,t)*(1.-smoothstep(.58,1.,t))*(1.-actor.low_blend)
	if reduced: w *= .55
	var grip := Vector3(.17,1.42 if high else 1.02,-.48)
	actor.hand(1,actor.to_global(grip),w)
	actor.hand(0,actor.to_global(Vector3(-.26,1.06,-.28)),w*.65)
	actor.head.rotation.x -= (.11 if high else .29)*w
static func pose(actor,i:int,p:Vector3,w:float) -> void:
	actor.hand(i,actor.to_global(p),clampf(w,0.,1.))
static func inhabitant(actor,at:Vector3,time:float,dt:float,reduced:bool) -> void:
	var role:String = actor.get_meta("role","")
	var t := time+float(actor.get_index())*.7
	var near:float = 1.-smoothstep(2.,4.,at.distance_to(actor.global_position))
	var local:Vector3 = actor.to_local(at)
	var yaw := clampf(atan2(-local.x,maxf(.35,-local.z)),-.64,.64)
	var portrait = actor.head.get_node_or_null("Portrait")
	if portrait and portrait.has_meta("eyes"):
		var moment := fposmod(t,4.7)
		var open := 1. if reduced else 1.-smoothstep(.0,.072,moment)*(1.-smoothstep(.078,.18,moment))
		var gaze := 0. if reduced else clampf((actor.head.rotation.y-yaw)*near*.012+.0018*sin(t*2.3),-.008,.008)
		for eye in portrait.get_meta("eyes"):
			eye[0].scale.y = eye[1]*maxf(.04,open)
		for pupil in portrait.get_meta("pupils"):
			pupil[0].position.x = pupil[1]+gaze
	actor.head.rotation.y = lerp_angle(actor.head.rotation.y,lerpf(0. if reduced else .14*sin(t*.85),yaw,near),minf(1.,dt*4.))
	var beat := 0. if reduced else fposmod(t,7.)
	var w:float = smoothstep(.55,1.36,beat)*(1.-smoothstep(4.6,5.6,beat))*(1.-near*.62)
	# A small acknowledgment in the pause between tasks.
	var nod := near*smoothstep(5.6,5.92,beat)*(1.-smoothstep(5.92,6.44,beat))
	actor.head.rotation.x -= nod*.18
	match role:
		"Sela":
			var tap := pow(maxf(0.,cos(beat*TAU*1.65)),4.)
			pose(actor,1,Vector3(.127,1.13+.21*w,-.36),1.)
			actor.hands[1].global_basis = actor.global_basis
			pose(actor,0,Vector3(-.048+.057*tap,1.33,-.36),w)
			actor.head.rotation.x -= .19*w
		"Olan":
			var offset := .092*sin(beat*2.6)
			pose(actor,0,Vector3(-.12,1.23,-.38),.75+.25*w)
			pose(actor,1,Vector3(.11+offset,1.27,-.39),w)
			actor.head.rotation.x -= .36*w
			actor.head.rotation.y -= offset*w
		"Jun":
			var haul := smoothstep(.1,.92,.5+.5*sin(beat*3.35))
			for i in 2:
				var h := haul if i==0 else 1.-haul
				pose(actor,i,Vector3((i*2.-1.)*.12,1.37-.24*h,-.48+.23*h),.25+.75*w)
			actor.head.rotation.x -= .14*w
		"Nima":
			pose(actor,0,Vector3(-.23,1.61,-.035),.22+.78*w)
			pose(actor,1,Vector3(.04,1.24,-.245),.58)
			actor.head.rotation.z = -.105*w
			actor.head.rotation.x += .13*w

