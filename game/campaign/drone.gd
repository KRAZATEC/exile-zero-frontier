extends CharacterBody3D
const Batch = preload("res://world/batch.gd")
var battery := 100.
var trail: Array[Vector3] = []
var returning := false
var pad := Vector3.ZERO
var reserve := 12.
var replans := 0
var blades: Array[Node3D] = []
var last_distance := 0.
var scan := 0.
var blocked := 0.
var shortcut_due := 0.
var frame := Node3D.new()
var rotors := Node3D.new()
var parcel := MeshInstance3D.new()
func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var hull := CollisionShape3D.new()
	hull.shape = SphereShape3D.new()
	hull.shape.radius = .32
	add_child(hull)
	add_child(frame)
	var b := Batch.new(frame,"Drone")
	frame.add_child(preload("res://resonance/kite.glb").instantiate())
	frame.add_child(rotors)
	for x in [-1,1]:
		for z in [-1,1]:
			var p := Vector3(.3*x,.08,.27*z)
			b.ring(p,.143,.172,Color("162234"),24)
			b.ring(p+Vector3.UP*.004,.156,.164,Color("7bfff2"),24)
			var hub := Node3D.new()
			rotors.add_child(hub)
			hub.position = p
			var blade := Batch.new(hub,"Rotor")
			blade.box(Vector3.ZERO,Vector3(.269,.019,.034),Color("1e3f47"))
			blade.box(Vector3.ZERO,Vector3(.059,.061,.059),Color("f1e5d3"))
			blade.finish(null,false)
			blades.append(hub)
	b.finish()
	parcel.mesh = BoxMesh.new()
	parcel.mesh.size = Vector3(.26,.15,.32)
	parcel.position.y = -.15
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("e47621")
	parcel.material_override = paint
	frame.add_child(parcel)
	hide()
func launch(at:Vector3,loaded:bool,forward:=Vector3.ZERO) -> bool:
	if battery<17.: return false
	position = at
	if test_move(transform,Vector3.UP*.9): return false
	position.y += .9
	if forward.length_squared()>.5:
		var found := false
		for angle in [0.,PI*.5,-PI*.5,PI]:
			var travel := forward.rotated(Vector3.UP,angle)*1.12
			if not test_move(transform,travel):
				position += travel
				found = true
				break
		if not found: return false
	returning = false
	scan = 0.
	blocked = 0.
	shortcut_due = 0.
	velocity = Vector3.ZERO
	frame.rotation = Vector3.ZERO
	trail.assign([position])
	replans = 0
	last_distance = 0.
	parcel.visible = loaded
	show()
	return true
func dock() -> void:
	hide()
	scan = 0.
	returning = false
func tick(dt:float,dir:Vector3,rise:float) -> bool:
	if not visible:
		battery = minf(100.,battery+dt*100./60.)
		return false
	var distance := position.distance_to(trail[0])
	reserve = 12.+(.7/6.)*maxf(distance,trail.size()*2.)
	for i in blades.size():
		blades[i].rotation.y += dt*(46.+velocity.length()*2.)*(1. if i%2 else -1.)
	if distance>110. or battery<reserve:
		returning = true
	var desired := dir*9.+Vector3.UP*rise*4.
	if returning:
		while trail.size()>0 and position.distance_to(trail.back())<.6:
			trail.pop_back()
		if blocked>.6 and replans<2 and not trail.is_empty():
			replans += 1
			blocked = 0.
			var plan := preload("res://production/pathfinder.gd").flight(self,trail.front(),trail,pad)
			if not plan.is_empty(): trail = plan
		if trail.is_empty() or (blocked>1. and replans>=2) or battery<=0.:
			dock()
			return true
		# Sweep the drone hull before bypassing any intermediate breadcrumb.
		shortcut_due -= dt
		if shortcut_due<=0. and trail.size()>1:
			shortcut_due = .22
			for index in range(maxi(0,trail.size()-6),trail.size()-1):
				var segment := trail[index]-position
				if segment.length_squared()<=100. and not test_move(global_transform,segment):
					trail.resize(index+1)
					last_distance = INF
					break
		desired = (trail.back()-position).limit_length(3.)*2.
	elif distance>90. and dir.dot(position-trail[0])>0.:
		desired *= .35
	velocity = velocity.move_toward(desired,dt*12.)
	var heading := atan2(-velocity.x,-velocity.z)
	if Vector2(velocity.x,velocity.z).length()>.55:
		frame.rotation.y = lerp_angle(frame.rotation.y,heading,minf(1.,dt*6.))
	var local := velocity.rotated(Vector3.UP,-frame.rotation.y)
	frame.rotation.x = lerpf(frame.rotation.x,local.z*.024,dt*7.)
	frame.rotation.z = lerpf(frame.rotation.z,-local.x*.03,dt*7.)
	var hit := move_and_collide(velocity*dt)
	if hit:
		var sliding := hit.get_remainder().slide(hit.get_normal())
		move_and_collide(sliding)
		velocity = velocity.slide(hit.get_normal())
		if returning: blocked += dt
	elif not returning and position.distance_to(trail.back())>1.7: trail.append(position)
	if returning:
		var remaining := position.distance_to(trail.back())
		if remaining>=last_distance-.002 and not hit: blocked += dt
		elif not hit: blocked = 0.
		last_distance = remaining
	battery = maxf(0.,battery-dt*(.35+.35*minf(1.,velocity.length()/9.)))
	return false
