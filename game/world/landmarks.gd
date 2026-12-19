extends Node3D

const Route = preload("res://world/route.gd")
const Batch = preload("res://world/batch.gd")
const IVORY := Color("eee2c8")
const IRON := Color("414453")
const INK := Color("18293a")
const COPPER := Color("e56122")
const AMBER := Color("ff9c36")
var gate := preload("res://world/signal_gate.gd").new()
var beacon := Node3D.new()
var structure := Batch.new(self,"Architecture")
var circuits := Batch.new(self,"MastLine")
var module_area := Area3D.new()
var handles: Array[Transform3D] = []
var module_mount := Node3D.new()
var line_paint := StandardMaterial3D.new()
var module_light := OmniLight3D.new()
var home_light := OmniLight3D.new()
var target := Route.point(Route.POINTS[Route.LAST])+Vector3.UP*1.18

func _ready() -> void:
	add_child(gate)
	add_child(beacon)
	_home()
	_beacon()
	_outpost()
	_trail()
	structure.finish()
	line_paint.albedo_color = Color("547079")
	line_paint.emission_enabled = true
	line_paint.emission = Color("60fff2")
	line_paint.emission_energy_multiplier = 0.
	circuits.finish(line_paint,false)

func restore() -> void:
	module_mount.hide()
	gate.restore()
	beacon.show()
	line_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line_paint.albedo_color = Color("19e5d6")
	line_paint.emission_energy_multiplier = .22
	home_light.visible = true

func _label(text: String, pos: Vector3, axes: Basis, scale_m: float, tint := IVORY) -> void:
	var sign_label := Label3D.new()
	sign_label.text = text
	sign_label.font_size = 80
	sign_label.outline_size = 0
	sign_label.modulate = tint
	sign_label.pixel_size = scale_m / 80.
	sign_label.transform = Transform3D(axes,pos)
	add_child(sign_label)

func _fork(base: Vector3, axes: Basis, s: float) -> void:
	var up := Vector3.UP*s
	var x := axes.x*s
	structure.box(base+up*.28,Vector3(.86,.56,.86)*s,INK,axes,true)
	structure.box(base+up*1.56,Vector3(.34,2.5,.38)*s,IRON,axes,true)
	structure.box(base+up*.95,Vector3(.43,.69,.46)*s,COPPER,axes)
	structure.box(base+up*1.4,Vector3(.41,.12,.44)*s,IVORY,axes)
	for k: int in [-1,1]:
		var arm := base+up*3.12+x*.57*k
		structure.beam(base+up*2.57,arm,.25*s,IRON)
		structure.box(arm+up*.81,Vector3(.25,1.78,.31)*s,IVORY,axes)
		structure.box(arm+up*1.64,Vector3(.28,.23,.34)*s,COPPER,axes)
		circuits.box(arm+up*.79,Vector3(.266,1.28,.332)*s,Color.WHITE,axes)
	circuits.box(base+up*2.06,Vector3(.37,.71,.4)*s,Color.WHITE,axes)

func _home() -> void:
	var c := Route.point(Route.POINTS[0])
	var axes := Basis(Vector3.UP, Route.heading(Route.POINTS[1]-Route.POINTS[0]))
	structure.ring(c+Vector3.UP*.009,.001,6.,IRON)
	structure.ring(c+Vector3.UP*.013,4.98,5.86,INK)
	structure.ring(c+Vector3.UP*.016,5.38,5.7,COPPER,72,4)
	structure.ring(c+Vector3.UP*.018,4.85,4.93,IVORY)
	structure.ring(c+Vector3.UP*.017,1.9,2.06,IVORY,72,6)
	circuits.ring(c+Vector3.UP*.022,5.81,6.,Color.WHITE,96,8)
	for i in 24:
		var b := axes.rotated(Vector3.UP,i*TAU/24)
		structure.box(c+b.x*3.47+Vector3.UP*.014, Vector3(2.86,.004,.024),INK,b)
		structure.box(c+b.x*4.62+Vector3.UP*.023, Vector3(.28,.008,.14),AMBER,b)
	for k: int in [-1,1]:
		var pad := c+axes*Vector3(k*4.4,0,-3.85)
		_fork(pad,axes,1.3 if k<0 else .69)
		for j in 3:
			var base := c+axes*Vector3(k*5.4,0,1.6-j*1.6)
			structure.box(base+Vector3.UP*.44,Vector3(.54,.88,1.46),INK,axes,true)
			structure.box(base+Vector3.UP*.74,Vector3(.57,.19,1.51),COPPER,axes)
	# The return face of the gantry looks up the trail.
	var gantry := c+axes.z*6.1+Vector3.UP*4.65
	structure.box(gantry,Vector3(9.,1.,.55),INK,axes,true)
	for k: int in [-1,1]:
		structure.box(gantry+axes.x*4.2*k-Vector3.UP*2.3,Vector3(.48,4.68,.44),IRON,axes,true)
		circuits.box(gantry+axes.x*3.4*k,Vector3(1.,.15,.58),IVORY,axes)
	_label("H A V E N    /    0 1",gantry-axes.z*.28,axes.rotated(Vector3.UP,PI),.56)
	home_light.position = c+Vector3.UP*2.6
	home_light.light_color = Color("60fff2")
	home_light.omni_range = 9.
	home_light.light_energy = 4.
	home_light.visible = false
	add_child(home_light)

func _beacon() -> void:
	# A cyan column and a stack of rings make home visible over the canyon rim.
	var top := Route.point(Route.POINTS[0]) + Vector3.UP * 6.9
	var beam := Batch.new(beacon, "HavenSignal")
	beam.box(top+Vector3.UP*26,Vector3(.27,52,.27),Color.WHITE)
	for i in 4:
		beam.ring(top+Vector3.UP*(4+i*3),1.6+i*.46,1.9+i*.46,Color.WHITE)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color("80ffed")
	glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam.finish(glow,false)
	beacon.hide()

func _trail() -> void:
	for t in [.12,.31,.69,.88]:
		var p := Route.POINTS[1].lerp(Route.POINTS[3],t)
		var basis_lane := Basis(Vector3.UP, Route.heading(Route.POINTS[3]-Route.POINTS[1]))
		for side in [-1,1]:
			var post: Vector3 = Route.point(p)+basis_lane.x*side*3.6
			structure.box(post+Vector3.UP*.54,Vector3(.22,1.16,.22),INK,basis_lane,true)
			circuits.box(post+Vector3.UP*1.18,Vector3(.25,.56,.25),IVORY,basis_lane)
	for leg in Route.LAST:
		var a: Vector2 = Route.POINTS[leg]
		var b: Vector2 = Route.POINTS[leg+1]
		var n := roundi(a.distance_to(b)/16.)
		var side := a.direction_to(b).orthogonal()
		var axes := Basis(Vector3.UP,Route.heading(b-a))
		for i in range(1,n):
			var pt := a.lerp(b,float(i)/n)
			var base := Route.point(pt+side*4.1)
			if i==n-1 or i==2:
				_fork(base,axes,1.25 if i==n-1 else .83)
			else:
				structure.box(base+Vector3.UP*.67,Vector3(.19,1.4,.23),INK,axes,true)
				structure.box(base+Vector3.UP*.72,Vector3(.22,.46,.25),COPPER,axes)
				circuits.box(base+Vector3.UP*1.24,Vector3(.22,.38,.25),IVORY,axes)
			var flag := Route.point(pt-side*4.8)
			if i%3 == 1:
				structure.box(flag+Vector3.UP*1.83,Vector3(.085,3.7,.085),IRON,axes,true)
				structure.box(flag+Vector3.UP*2.64-axes.x*.34,Vector3(.66,1.8,.045),COPPER,axes)
				for h in [2.92,3.14]:
					structure.box(flag+Vector3.UP*h-axes.x*.34,Vector3(.68,.095,.055),IVORY,axes)
	# Two abandoned spans flank the valley's giant tuning fork.
	var center := Vector3(140,0,-98)
	_fork(center,Basis(Vector3.UP,-1.2),12.)
	for j in range(-3,4):
		if j==0 or j==-2:
			continue
		var p := center+Vector3(19*j,26.,0)
		structure.box(p,Vector3(18.7,1.6,6),IRON,Basis.IDENTITY,true)
		structure.box(p+Vector3.UP*.78,Vector3(18.8,.52,6.2),COPPER)
		structure.box(p-Vector3.UP*14,Vector3(2.1,28,3),IRON,Basis.IDENTITY,true)
		for k: int in [-1,1]:
			structure.beam(p-Vector3.UP*8,p+Vector3(k*8,0,0),1.1,IRON)

func _outpost() -> void:
	var c := Route.point(Route.POINTS[4])
	var axes := Basis(Vector3.UP,Route.heading(Route.POINTS[4]-Route.POINTS[3]))
	var roof := c+Vector3.UP*4.6
	structure.box(roof,Vector3(12,.48,10),IRON,axes,true)
	structure.box(roof+Vector3.UP*.31,Vector3(11.7,.18,9.7),IVORY,axes)
	structure.box(roof+axes.z*4.95,Vector3(11.98,1.,.32),COPPER,axes)
	_label("0 7    /    N A C R E     R E L A Y",roof+axes.z*5.13,axes,.64)
	structure.box(c-axes.z*4+Vector3.UP*2.1,Vector3(10,4.4,.3),INK,axes,true)
	_label("07",c-axes.z*3.78+Vector3.UP*2.84,axes,1.32,IVORY)
	for i in range(-4,5):
		if absi(i)>1:
			var rack := c+axes*Vector3(1.02*i,2.23,-3.75)
			structure.box(rack,Vector3(.92,3.8,.23),IRON,axes)
			for j in 8:
				structure.box(rack+axes*Vector3(0,1.29-.17*j,.154),Vector3(.65,.074,.088),INK,axes)
			structure.box(rack+axes*Vector3(0,-.61,.154),Vector3(.94,.27,.088),COPPER,axes)
	for k: int in [-1,1]:
		circuits.box(c+axes*Vector3(1.39*k,2.4,-3.6),Vector3(.07,3.45,.08),IVORY,axes)
		for j: int in [-1,1]:
			var pillar := c+axes*Vector3(4.65*k,0,3.85*j)
			structure.box(pillar+Vector3.UP*2.2,Vector3(.56,4.5,.56),IVORY,axes,true)
			structure.box(pillar+Vector3.UP*.88,Vector3(.72,1.74,.72),COPPER,axes)
			structure.beam(pillar+Vector3.UP*2.7,pillar+Vector3.UP*4.45-axes.x*1.55*k,.31,IRON)
		for j in 3:
			var crate := c+axes*Vector3(k*3.24,.54,-2.96+j*1.47)
			structure.box(crate,Vector3(1.22,1.08,1.25),IRON,axes,true)
			structure.box(crate+Vector3.UP*.25,Vector3(1.25,.21,1.28),AMBER,axes)
	_fork(c+axes*Vector3(-8,0,-2),axes,3.6)
	structure.ring(c+Vector3.UP*.02,1.74,1.93,AMBER,48,4)
	structure.box(c+Vector3.UP*.35,Vector3(.82,.7,.82),INK,axes,true)
	structure.box(c+Vector3.UP*.74,Vector3(1.2,.14,1.2),IVORY,axes)
	add_child(module_mount)
	var item := Batch.new(module_mount,"EmergencyModule")
	item.box(target,Vector3(.89,.69,.65),Color("ff660b"),axes)
	for k: int in [-1,1]:
		item.box(target+axes.x*.378*k,Vector3(.087,.77,.71),INK,axes)
		item.box(target+Vector3.UP*.43+axes.x*.22*k,Vector3(.07,.2,.1),IVORY,axes)
		item.box(target+axes.z*.34*k,Vector3(.44,.21,.05),INK,axes)
		for j in range(-1,2):
			item.box(target+axes.z*.38*k+axes.x*j*.12,Vector3(.068,.125,.044),IVORY,axes)
	item.box(target+Vector3.UP*.54,Vector3(.52,.08,.1),COPPER,axes)
	module_mount.add_child(module_area)
	module_area.position = target
	module_area.collision_layer = 32
	module_area.collision_mask = 0
	var region := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = .4
	region.shape = sphere
	module_area.add_child(region)
	for i in 4:
		var side := axes*Basis(Vector3.UP,i*PI*.5)
		var handle := target+side.z*(.48 if i%2==0 else .54)+Vector3.UP*.09
		item.box(handle,Vector3(.38,.049,.045),IVORY,side)
		for j in [-1,1]:
			item.box(handle+side.x*j*.17-side.z*.075,Vector3(.04,.05,.16),COPPER,side)
		handles.append(Transform3D(side,handle))
	item.finish()
	module_light.position = target+Vector3.UP*.65+axes.z*.6
	module_light.light_color = AMBER
	module_light.light_energy = 5.
	module_light.omni_range = 4.
	module_mount.add_child(module_light)
