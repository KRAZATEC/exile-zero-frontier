extends Node3D

# Articulated suit. Joint origins coincide with the rigid links of the IK chains.
const Presets = preload("res://core/preferences.gd")
var visor := ShaderMaterial.new()
var low_blend := 0.
const SHELL := Color("e4dfcf")
const LINER := Color("303644")
const SEAL := Color("1a2632")
const ORANGE := Color("f27623")
const GLASS := Color("223d51")
const LIGHT := Color("73fff2")
var hips: Node3D
var arms: Array[Node3D]
var thighs: Array[Node3D]
var shins: Array[Node3D]
var boots: Array[Node3D]
var materials: Dictionary[Color,StandardMaterial3D]
var phase := 0.
var blend := 0.
var payload: Node3D
var aerial: Node3D
var head: Node3D
var elbows: Array[Node3D]
var hands: Array[Node3D]
var plant := [false,false]
var resting := [false,false]
var strike_id := [0,0]
var support: Array[Node3D] = [null,null]
var contact: Array[Transform3D] = [Transform3D.IDENTITY,Transform3D.IDENTITY]
var targets: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
var target_axes: Array[Basis] = [Basis.IDENTITY,Basis.IDENTITY]
var aerial_speed := 0.
var impact := 0.
var rise := 0.
var clock := 0.
var reach_error := INF
var gait_length := 1.
var faded := 0.
var parts: Array[MeshInstance3D] = []

func fade(distance: float) -> void:
	var next := 1.-smoothstep(.44,1.09,distance)
	if is_equal_approx(faded,next):
		return
	faded = next
	visible = faded<.99
	for mesh in parts:
		mesh.transparency = faded

func _joint(parent: Node3D, at: Vector3) -> Node3D:
	var joint := Node3D.new()
	parent.add_child(joint)
	joint.position = at
	return joint

func _part(parent: Node3D, pos: Vector3, size: Vector3, color: Color, kind := 0) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	if kind == 1:
		var shape := SphereMesh.new()
		shape.radial_segments = 28
		shape.rings = 14
		piece.mesh = shape
	elif kind == 2:
		var drum := CylinderMesh.new()
		drum.height = 1.
		drum.radial_segments = 24
		piece.mesh = drum
	else:
		piece.mesh = BoxMesh.new()
	if not materials.has(color):
		var paint := StandardMaterial3D.new()
		paint.albedo_color = color
		paint.roughness = .23 if color==GLASS else .68
		paint.metallic = .5 if color==GLASS else .04
		if color==LIGHT:
			paint.emission_enabled = true
			paint.emission = LIGHT
		materials[color] = paint
	piece.material_override = materials[color]
	piece.position = pos
	piece.scale = size
	parent.add_child(piece)
	parts.append(piece)
	return piece

func _mount(parent:Node3D,model:PackedScene,side:=1) -> void:
	var piece := model.instantiate() as Node3D
	parent.add_child(piece)
	piece.scale.x = side
	for mesh:MeshInstance3D in piece.find_children("*","MeshInstance3D",true,false):
		parts.append(mesh)
		for i in mesh.mesh.get_surface_count():
			var mat := mesh.mesh.surface_get_material(i)
			if mat.resource_name.begins_with("shell") or mat.resource_name.begins_with("rescue"):
				var key := SHELL if mat.resource_name.begins_with("shell") else ORANGE
				if not materials.has(key): materials[key] = mat.duplicate()
				mesh.set_surface_override_material(i,materials[key])

func _ready() -> void:
	hips = _joint(self,Vector3(0,.91,0))
	_part(hips,Vector3.ZERO,Vector3(.4,.28,.33),LINER,1)
	_part(hips,Vector3(0,.2,0),Vector3(.38,.42,.32),SEAL,2)
	_mount(hips,preload("res://resonance/mantle.glb"))
	_part(hips,Vector3(0,.12,0),Vector3(.44,.071,.34),ORANGE,2)
	_part(hips,Vector3(0,.546,0),Vector3(.37,.1,.34),SEAL,2)
	_part(hips,Vector3(0,.58,0),Vector3(.37,.036,.35),ORANGE,2)
	head = _joint(hips,Vector3(0,.735,-.022))
	_part(head,Vector3.ZERO,Vector3(.39,.39,.4),SHELL,1)
	_part(head,Vector3(0,0,-.066),Vector3(.385,.31,.37),SEAL,1)
	var glass := _part(head,Vector3(0,.005,-.088),Vector3(.386,.278,.358),GLASS,1)
	visor.shader = preload("res://actors/player/visor.gdshader")
	glass.material_override = visor
	_part(head,Vector3(0,.137,-.103),Vector3(.26,.044,.14),SHELL,1)
	_part(head,Vector3(0,.144,-.151),Vector3(.104,.031,.07),SEAL)
	_part(head,Vector3(0,.147,-.188),Vector3(.075,.013,.009),LIGHT)
	_part(head,Vector3(0,-.122,-.127),Vector3(.166,.051,.069),LINER)

	_part(head,Vector3(0,-.04,.184),Vector3(.15,.052,.026),LINER)
	_part(head,Vector3(0,-.04,.204),Vector3(.107,.013,.009),LIGHT)
	var pack := _joint(hips,Vector3(0,.32,.224))
	_mount(pack,preload("res://resonance/rebreather.glb"))
	aerial = _joint(pack,Vector3(-.181,.15,0))
	_part(aerial,Vector3(0,.29,0),Vector3(.015,.59,.015),SEAL,2)
	_part(aerial,Vector3(0,.58,0),Vector3(.026,.064,.026),ORANGE,2)
	_part(aerial,Vector3(0,.63,0),Vector3(.025,.036,.025),LIGHT,1)

	payload = _joint(pack,Vector3(0,.068,.184))
	_part(payload,Vector3.ZERO,Vector3(.29,.2,.096),Color("ff660b"))
	_part(payload,Vector3(0,0,.05),Vector3(.14,.04,.012),LIGHT)
	payload.hide()
	for side: int in [-1,1]:
		_part(head,Vector3(.184*side,-.01,0),Vector3(.134,.049,.134),LINER,2).rotation.z = PI*.5
		_part(head,Vector3(.21*side,-.01,0),Vector3(.09,.014,.09),ORANGE,2).rotation.z = PI*.5

		var arm := _joint(hips,Vector3(.249*side,.435,0))
		arms.append(arm)
		arm.rotation.z = side*.11
		_mount(arm,preload("res://resonance/sleeve.glb"),side)
		var elbow := _joint(arm,Vector3(0,-.294,0))
		elbows.append(elbow)
		elbow.rotation.x = .23
		_mount(elbow,preload("res://resonance/wrist.glb"),side)
		var glove := _joint(elbow,Vector3(0,-.29,0))
		hands.append(glove)
		_mount(glove,preload("res://resonance/mitt.glb"),side)
		var thigh := _joint(hips,Vector3(.115*side,-.03,0))
		thighs.append(thigh)
		_mount(thigh,preload("res://resonance/leg.glb"),side)
		var shin := _joint(thigh,Vector3(0,-.412,0))
		shins.append(shin)
		_mount(shin,preload("res://resonance/gaiter.glb"))
		var boot := _joint(shin,Vector3(0,-.395,0))
		boots.append(boot)
		_mount(boot,preload("res://resonance/tread.glb"))

	set_palette("haven")
	preload("res://production/outfit.gd").details(self)

func set_palette(id: String) -> void:
	var i := maxi(0,Presets.SUITS.find(id))
	materials[SHELL].albedo_color = Presets.SHELLS[i]
	materials[ORANGE].albedo_color = Presets.ACCENTS[i]
	visor.set_shader_parameter("tint",Presets.GLASS[i])

var attention := 0.
var work := 0.
var condensation:MeshInstance3D
func exhale(cold:bool) -> void:
	if not cold:
		if condensation: condensation.hide()
		return
	if not condensation:
		condensation = MeshInstance3D.new()
		condensation.name = "Exhaust"
		var mist := SphereMesh.new()
		mist.radial_segments = 12
		mist.rings = 6
		condensation.mesh = mist
		var mat := StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.proximity_fade_enabled = true
		mat.proximity_fade_distance = .075
		condensation.material_override = mat
		condensation.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		head.add_child(condensation)
	var t := fposmod(clock,lerpf(3.6,1.7,blend))/1.12
	condensation.visible = t<1.
	if t>=1.: return
	condensation.position = Vector3(.022+.09*t,-.126+.13*t*t,-.255-.37*t)
	condensation.scale = Vector3(.12,.065,.16)*(.37+1.8*t)
	condensation.material_override.albedo_color = Color(.78,.92,1.,.16*sin(t*PI))
func field_pose(dt:float,cutting:bool,sweep:float,heat:float,air:float,front:float,zone:int,reduced:bool) -> void:
	exhale(zone==5 and not reduced)
	var still := (1.-blend)*(1.-low_blend)
	attention = attention+dt if still>.95 else 0.
	work = move_toward(work,1. if cutting else 0.,dt*9.)
	var t := clock
	if work>0.:
		var cycle := .023*sin(t*26.) if not reduced else 0.
		for i in 2:
			var grip := Vector3((i*2.-1.)*.105,1.19+cycle,-.47+i*.1)
			hand(i,to_global(grip),work)
		head.rotation.x -= .22*work
		return
	if sweep>0.:
		var p := 1.-sweep/.88
		var pulse := sin(p*PI)
		hand(0,to_global(Vector3(lerpf(-.32,.08,p),1.44,-.41)),pulse)
		head.rotation.x -= .21*pulse
		return
	if air<36. and zone==3:
		hand(1,to_global(Vector3(.063,1.51,-.248)),.9)
		head.rotation.x -= .16+.09*sin(6.*t)
	elif heat>58. and zone==5:
		for i in 2:
			hand(i,to_global(Vector3((1.-2.*i)*.15,1.24+.065*i+(.012*sin(t*29.) if not reduced else 0.),-.25)),.84)
	elif front>.58 and zone in [1,5]:
		hand(0,to_global(Vector3(-.024,1.77,-.264)),smoothstep(.58,.95,front))
		head.rotation.x -= .12
	elif still>.95 and not reduced:
		var interval := fposmod(attention,22.)
		var shift := smoothstep(7.55,8.48,interval)*(1.-smoothstep(10.11,11.26,interval))
		hips.rotation.z += .047*shift
		head.rotation.z = -.038*shift
		var read := smoothstep(4.,4.6,interval)*(1.-smoothstep(6.7,7.3,interval))
		var wipe := smoothstep(12.,12.65,interval)*(1.-smoothstep(13.55,14.16,interval))
		var listen := smoothstep(17.,17.45,interval)*(1.-smoothstep(18.9,19.6,interval))
		if read>.001:
			hand(0,to_global(Vector3(.013,1.337,-.358)),read)
			hand(1,to_global(Vector3(.069,1.31+.014*sin(t*9.),-.349)),read)
			head.rotation.x -= .42*read
		if wipe>.001:
			hand(1,to_global(Vector3(lerpf(-.087,.176,smoothstep(12.54,13.66,interval)),1.631,-.302)),wipe)
		if listen>.001:
			hand(0,to_global(Vector3(-.233,1.62,-.02)),listen)
			head.rotation.x += .14*listen
func signal_for_help(time:float,point:Vector3,reduced:bool) -> void:
	var offset := to_local(point)
	var weight := smoothstep(2.,6.,offset.length())
	head.rotation.y = clampf(-offset.x*.17,-.6,.6)
	hand(0,to_global(Vector3(.06,1.14,-.268)),.93)
	var lift := .45 if reduced else sin(time*4.4)
	hand(1,to_global(Vector3(.381+.105*lift,1.779+.046*lift,-.048)),weight)

func release() -> void:
	exhale(false)
	aerial_speed = 0.
	attention = 0.
	work = 0.
	gripping = [false,false]
	rung_foot = [-1,-1]
	plant = [false,false]
	resting = [false,false]
	support = [null,null]
	reach_error = INF

# Rigid two-bone solve. Each segment uses its own local -Y as its long axis.
func _align(joint: Node3D, toward: Vector3, side: Vector3) -> void:
	var y := (joint.global_position-toward).normalized()
	var z := side.cross(y).normalized()
	if z.length_squared()>.1:
		joint.global_basis = Basis(y.cross(z),y,z)

func _solve(a: Node3D, b: Node3D, tip: Node3D, goal: Vector3, pole: Vector3) -> void:
	var upper := b.position.length()
	var lower := tip.position.length()
	var delta := goal-a.global_position
	var axis := delta.normalized()
	var d := clampf(delta.length(),absf(upper-lower)+.001,upper+lower-.0001)
	var along := (upper*upper-lower*lower+d*d)/(2.*d)
	var offset := pole.slide(axis).normalized()
	if offset.length_squared()<.001:
		offset = global_basis.x.slide(axis).normalized()
	var elbow := a.global_position+axis*along+offset*sqrt(maxf(0.,upper*upper-along*along))
	var side := axis.cross(offset).normalized()
	if side.dot(global_basis.x)<0.:
		side = -side
	_align(a,elbow,side)
	_align(b,goal,side)

func _leg(i: int, ankle: Vector3, axes: Basis) -> void:
	_solve(thighs[i],shins[i],boots[i],ankle,-global_basis.z+global_basis.x*(i*2.-1.)*.13)
	boots[i].global_basis = axes

func hand(i: int, grip: Vector3, amount: float) -> float:
	var point := hands[i].global_position.lerp(grip,amount)
	_solve(arms[i],elbows[i],hands[i],point,global_basis.z*.52-Vector3.UP+global_basis.x*(i*2.-1.)*.45)
	reach_error = hands[i].global_position.distance_to(grip)
	return reach_error

func _arm(i: int, swing: float, flex: float) -> void:
	arms[i].rotation = Vector3(swing,0,(i*2.-1.)*.13)
	elbows[i].rotation = Vector3(flex,0,0)

func _ground(i: int, at: Vector3) -> Vector3:
	var ray := PhysicsRayQueryParameters3D.create(at+Vector3.UP*.31,at-Vector3.UP*.36,257)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty() or hit.normal.y<.72:
		support[i] = null
		return at
	support[i] = hit.collider
	var floor_up: Vector3 = hit.normal
	var right := global_basis.x.slide(floor_up).normalized()
	var axes := Basis(right,floor_up,right.cross(floor_up))
	contact[i] = support[i].global_transform.affine_inverse()*Transform3D(axes,hit.position)
	return hit.position

func _foot(i: int, stride_phase: float, speed: float, ground: bool, dt: float) -> bool:
	var side := (i*2.-1.)*.123
	var duty := lerpf(.59,.29,smoothstep(1.6,6.2,speed))
	var span := minf(.30,gait_length*duty*.5)
	var base := to_global(Vector3(side,0,0))
	var idle := speed<.12
	var down := ground and (idle or stride_phase<duty)
	var touch: bool = down and (not plant[i] or resting[i]!=idle)
	var z := 0. if idle else -span
	var loft := 0.
	if not down:
		var k := clampf((stride_phase-duty)/(1.-duty),0.,1.)
		z = lerpf(span,-span,smoothstep(.0,1.,k))
		loft = sin(PI*k)*lerpf(.11,.29,smoothstep(1.5,6.6,speed))
		if not ground:
			z = -.27 if i==0 else .28
			loft = .13+.11*smoothstep(-5.,5.,rise) if i==0 else .08
	var sole := base+global_basis.z*z
	if down and (touch or not is_instance_valid(support[i])):
		_ground(i,sole)
	if down and is_instance_valid(support[i]):
		var frame: Transform3D = support[i].global_transform*contact[i]
		# A pivot, sudden change of speed or teleport initiates a new step.
		if Vector2(frame.origin.x-base.x,frame.origin.z-base.z).length()>.337 or frame.basis.z.dot(global_basis.z)<.66:
			_ground(i,base)
			touch = true
			if is_instance_valid(support[i]):
				frame = support[i].global_transform*contact[i]
		sole = frame.origin
		target_axes[i] = frame.basis
	elif ground:
		sole = _ground(i,sole)
		target_axes[i] = global_basis*Basis(Vector3.RIGHT,-loft*1.2)
	else:
		target_axes[i] = global_basis*Basis(Vector3.RIGHT,-.29)
	targets[i] = sole+target_axes[i].y*.1275+Vector3.UP*loft
	plant[i] = down and is_instance_valid(support[i])
	resting[i] = idle
	if touch:
		strike_id[i] += 1
	return touch and not idle

func stride(speed: float, dt: float, low: bool, grounded: bool) -> bool:
	clock += dt
	low_blend = move_toward(low_blend,1. if low else 0.,dt*8.)
	blend = move_toward(blend,clampf(speed/2.,0.,1.),dt*6.67)
	aerial.scale.y = 1.-low_blend*.64
	var lean := clampf(-rise*.045,-.18,.24)+.045*blend*sin(TAU*phase)
	if OS.has_feature("mobile"):
		aerial.rotation.x = 0.
	else:
		var h := minf(dt,.04)
		aerial_speed += ((lean-aerial.rotation.x)*235.-aerial_speed*21.)*h
		aerial.rotation.x = clampf(aerial.rotation.x+aerial_speed*h,-.24,.29)
	var run := smoothstep(2.,5.9,speed)
	gait_length = lerpf(lerpf(1.02,2.04,run),.81,low_blend)
	phase = fposmod(phase+dt*minf(speed,6.6)/gait_length,1.)
	var wave := cos(TAU*phase)
	var breath := sin(clock*2.8)*.005*(1.-blend)
	hips.rotation = Vector3(-.08*blend-.18*run-.78*low_blend, sin(phase*TAU)*.065*blend, .032*wave*blend)
	head.rotation.x = -.68*hips.rotation.x
	head.rotation.z = 0.
	var level := .907+breath-.401*low_blend-impact-.035*blend*absf(wave)
	hips.position.y = level
	var step := false
	var drop := 0.
	for i in 2:
		var f := fposmod(phase+i*.5,1.)
		step = _foot(i,f,speed,grounded,dt) or step
		var swing := cos(TAU*(f-.02))*blend
		_arm(i,-swing*(.42+.32*run)-.11*blend+.21*low_blend,.23+.86*blend+.26*run)
		if not grounded:
			_arm(i,.54 if i==1 else -.84,1.05)
		if plant[i]:
			var diff := thighs[i].global_position-targets[i]
			var allowed := sqrt(maxf(.0,.806*.806-diff.x*diff.x-diff.z*diff.z))
			drop = maxf(drop,diff.y-allowed)
	hips.position.y -= minf(.08,drop)
	for i in 2:
		_leg(i,targets[i],target_axes[i])
	return step

# Samples are relative to the authored rail or rung, in the same frame as the mesh.
var grip_goals: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
var gripping: Array[bool] = [false,false]
var rung_ids: Array[int] = [-1,-1]
var rung_foot: Array[int] = [-1,-1]

func _hold(i: int, goal: Vector3, amount: float, locked: bool) -> void:
	grip_goals[i] = goal
	gripping[i] = locked and amount>.999
	hand(i,goal,amount)

func _ladder_hand(tag: Node3D, index: int, max_index: int, side: float) -> Vector3:
	if index<=max_index:
		return tag.to_global(Vector3(side*.25,.30*index,.18))
	var rail_y := .30*max_index+minf(.70,.30*(index-max_index))
	return tag.to_global(Vector3(side*.49,rail_y,.16))

func _climb(tag: Node3D, t: float, height: float) -> void:
	var weight := smoothstep(.04,.16,t)*(1.-smoothstep(.82,.963,t))
	var level := clampf((t-.16)/.66,0.,1.)*height/.30
	var last := roundi(height/.30)
	var top := smoothstep(last-3.,last-.3,level)
	hips.position.y = .875-(.167+.14*top)*weight
	hips.rotation = Vector3(-(.17+.23*top)*weight,.06*sin(level*PI)*weight,0.)
	head.rotation.x = .34*weight
	for i in 2:
		var side := i*2.-1.
		var k := fposmod(level+i,2.)
		var base := floori((level+i)*.5)*2-i+4
		var swing := smoothstep(1.,2.,k)
		var a := _ladder_hand(tag,base,last,side)
		var b := _ladder_hand(tag,base+2,last,side)
		var grip := a.lerp(b,swing)+tag.global_basis.z*.099*sin(swing*PI)
		_arm(i,.06,.25)
		rung_ids[i] = base
		_hold(i,grip,weight,k<=1.)
		var other := fposmod(level+1-i,2.)
		var index := floori((level+1-i)*.5)*2-(1-i)+1
		var stride := smoothstep(1.,2.,other)
		rung_foot[i] = index if other<=1. and weight>.999 and index<=last else -1
		var target_y := minf(height,(index+stride*2.)*.30)+.1605
		var toe := tag.to_global(Vector3(side*.155,target_y,.31+.144*sin(PI*stride)))
		var idle := to_global(Vector3(side*.126,.1275,0))
		_leg(i,idle.lerp(toe,weight),global_basis)

func _vault(tag: Node3D, t: float, height: float) -> void:
	# Compress at takeoff, load both hands, tuck the legs and extend for landing.
	var tuck := smoothstep(.06,.335,t)*(1.-smoothstep(.565,.922,t))
	var brace := smoothstep(.04,.30,t)*(1.-smoothstep(.445,.72,t))
	var preload_weight := sin(PI*minf(1.,t/.22))
	var settle := sin(PI*smoothstep(.78,1.,t))
	var tall := smoothstep(.66,1.06,height)
	hips.position.y = .886-.135*preload_weight-.104*settle-(.60+.029*tall)*tuck
	hips.rotation = Vector3(-.09-.98*tuck-.135*brace,.14*sin(PI*t)*tuck,.075*tuck)
	head.rotation.x = .58*tuck
	var local_x := tag.to_local(global_position).x
	for i in 2:
		var side := i*2.-1.
		var foot := to_global(Vector3(side*(.123+.12*tuck),.1275+tuck*(.09+.085*i),(.32-.61*i)*tuck))
		_arm(i,-.15-.5*sin(PI*t),.31)
		var grip := tag.to_global(Vector3(local_x+side*.294,height+.047,.14))
		_hold(i,grip,brace,t>=.30 and t<=.445)
		rung_ids[i] = -1
		rung_foot[i] = -1
		_leg(i,foot,global_basis*Basis(Vector3.RIGHT,-.32*tuck))

func traverse(tag: Node3D, t: float, height: float, ladder: bool) -> void:
	if ladder:
		_climb(tag,t,height)
	else:
		_vault(tag,t,height)
