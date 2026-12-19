extends RigidBody3D

const Batch = preload("res://world/batch.gd")
const GRIP := [1.,.85,.72,.58,.46,.24]
const INK := Color("142435")
const IVORY := Color("dedace")
const RED := Color("ed551d")
const STEEL := Color("425368")
const GLASS := Color("1b4355")
const BASE := 1280.
const R := .43
var wheels: Array[Node3D] = []
var struts: Array[Node3D] = []
var spin := [0.,0.,0.,0.]
var prev := [-1.,-1.,-1.,-1.]
var angle := [0.,0.,0.,0.]
var contact_at:Array[Vector3] = [Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
var contact_normal:Array[Vector3] = [Vector3.UP,Vector3.UP,Vector3.UP,Vector3.UP]
var on_terrain := [false,false,false,false]
var load_n := [0.,0.,0.,0.]
var steer := 0.
var steer_input := 0.
var throttle := 0.
var parking := true
var occupied := false
var surface := 0
var wet := false
var slip := 0.
var grip := 1.
var charge := 100.
var wear := 100.
var payload := 0.
var gear: Array = []
var lamps := true
var headlamps: Array[SpotLight3D] = []
var bed := Node3D.new()
var upside := 0.
var contacts := 0
var cooldown := 0.
var paused := false
var last_speed := 0.
var passengers := 0

func speed() -> float:
	return -linear_velocity.dot(global_basis.z)

func capacity() -> int:
	return 240+(80 if "Brace" in gear else 0)+(60 if "Rack" in gear else 0)

func configure(parts: Array,cargo: float,seats: int) -> bool:
	if absf(speed())>.5 or cargo<0. or cargo>240+(80 if "Brace" in parts else 0)+(60 if "Rack" in parts else 0):
		return false
	gear = parts.duplicate()
	payload = cargo
	passengers = seats
	mass = BASE+payload+seats*75.+(40. if "Brace" in gear else 0.)
	center_of_mass_mode = CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0,-.147+payload*.44/mass,(payload*.93+seats*36.)/mass)
	bed.visible = payload>0.
	return true

func _ready() -> void:
	collision_layer = 4
	collision_mask = 257
	continuous_cd = true
	can_sleep = false
	angular_damp = 1.65
	linear_damp = .04
	inertia = Vector3(1970.,2260.,890.)
	var box := CollisionShape3D.new()
	box.shape = BoxShape3D.new()
	box.shape.size = Vector3(1.89,1.18,3.97)
	box.position.y = .31
	add_child(box)
	add_child(preload("res://dawn/wayfarer.glb").instantiate())
	for s in [-1.,1.]:
		var beam := SpotLight3D.new()
		add_child(beam)
		beam.position = Vector3(.67*s,.24,-2.15)
		beam.rotation.x = -.145
		beam.spot_range = 27.
		beam.spot_angle = 31.
		beam.light_energy = 2.
		headlamps.append(beam)
	add_child(bed)
	var case_model := preload("res://dawn/transit_case.glb").instantiate()
	bed.add_child(case_model)
	case_model.position = Vector3(0,.82,1.243)
	for i in 4:
		var wheel := Node3D.new()
		add_child(wheel)
		wheels.append(wheel)
		wheel.add_child(preload("res://dawn/traction.glb").instantiate())
		var link := Node3D.new()
		add_child(link)
		var rod := Batch.new(link,"Suspension")
		rod.box(Vector3.DOWN*.5,Vector3(.132,1.,.132),RED)
		rod.finish()
		struts.append(link)
	configure([],0.,0)

func recover(at: Vector3, yaw := 0.) -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = Transform3D(Basis(Vector3.UP,yaw),at+Vector3.UP*.92)
	spin.fill(0.)
	prev.fill(-1.)
	steer_input = 0.
	steer = 0.
	throttle = 0.
	parking = true
	upside = 0.
	cooldown = 1.
	last_speed = 0.
	charge = maxf(charge,15.)
	sleeping = false

func exit_point(actor: CharacterBody3D) -> Vector3:
	if linear_velocity.length()>.5 or global_basis.y.y<.85:
		return Vector3.INF
	var space := get_world_3d().direct_space_state
	for x in [-1.88,1.88]:
		var p := to_global(Vector3(x,.45,-.24))
		var ray := space.intersect_ray(PhysicsRayQueryParameters3D.create(p,p+Vector3.DOWN*2.4,257))
		if ray.is_empty() or ray.normal.y<.8:
			continue
		var q := PhysicsShapeQueryParameters3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = .37
		cap.height = 1.86
		q.shape = cap
		q.collision_mask = 261
		q.transform = Transform3D(Basis.IDENTITY,ray.position+Vector3.UP*.99)
		if space.intersect_shape(q,1).is_empty():
			return ray.position+Vector3.UP*.04
	return Vector3.INF

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var dt := state.step
	var pose := state.transform
	var v := state.linear_velocity
	var speed_m := -v.dot(pose.basis.z)
	var road := float(GRIP[surface])
	if "Snow tires" in gear:
		road += .18 if surface>=4 else -.08
	if wet and surface==1:
		road *= .8
	grip = move_toward(grip,road,dt/.12)
	var park := parking or not occupied
	var drive := 0. if park else throttle
	var limit := 3. if charge<=0. else (10. if wear<30. else 18.)
	var braking := park or drive*speed_m<-.4
	if braking or (drive>0. and speed_m>limit) or (drive<0. and speed_m< -minf(5.,limit)):
		drive = 0.
	var max_turn := deg_to_rad(lerpf(32.,11.,clampf(absf(speed_m)/18.,0.,1.)))
	steer = move_toward(steer,-steer_input*max_turn,dt*1.9)
	var rest := .54 if "Long struts" in gear else .48
	var space := state.get_space_state()
	contacts = 0
	slip = 0.
	for i in 4:
		var p := Vector3(.91 if i%2 else -.91,0,-1.325 if i<2 else 1.325)
		var top := pose*p
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(top,top-pose.basis.y*(rest+R),257,[get_rid()]))
		var length := rest
		var steering := steer if i<2 else 0.
		if not hit.is_empty() and hit.normal.y>.53:
			contacts += 1
			length = clampf(top.distance_to(hit.position)-R,.18,rest)
			var dx := rest-length
			var rate := 0. if prev[i]<0. else (dx-float(prev[i]))/dt
			prev[i] = dx
			var load_force := clampf(26000.*dx+4200.*rate,0.,18000.)
			load_n[i] = load_force
			contact_at[i] = hit.position
			contact_normal[i] = hit.normal
			on_terrain[i] = hit.collider.has_meta("imprints")
			var normal: Vector3 = hit.normal
			var origin: Vector3 = hit.position-pose.origin
			var patch := v+state.angular_velocity.cross(origin-pose.basis*center_of_mass)
			if hit.collider is RigidBody3D:
				patch -= hit.collider.linear_velocity+hit.collider.angular_velocity.cross(hit.position-hit.collider.global_position)
			var fwd := (-pose.basis.z).rotated(pose.basis.y,steering).slide(normal).normalized()
			var side := fwd.cross(normal)
			var rolling := patch.dot(fwd)
			var side_speed := patch.dot(side)
			var ratio := (R*float(spin[i])-rolling)/maxf(absf(rolling),2.)
			var turn := atan2(side_speed,maxf(absf(rolling),2.))
			var tire := Vector2(9000.*ratio,-14000.*turn).limit_length(grip*load_force)
			if park and v.length()<.5 and normal.y>.93:
				tire = (Vector2(fwd.y,side.y)*mass*9.81*.25-Vector2(rolling,side_speed)*4800.).limit_length(grip*load_force)
			var force := normal*load_force+fwd*tire.x+side*tire.y
			state.apply_force(force,origin)
			if hit.collider is RigidBody3D:
				hit.collider.apply_force(-force,hit.position-hit.collider.global_position)
			var torque := drive*400.-tire.x*R
			spin[i] += torque*dt/4.
			if braking:
				spin[i] = move_toward(spin[i],0.,dt*900./4.)
			elif absf(rolling)<4.:
				spin[i] = lerpf(spin[i],rolling/R,.48)
			slip = maxf(slip,absf(turn)+absf(ratio))
		else:
			prev[i] = -1.
			load_n[i] = 0.
		angle[i] = fposmod(float(angle[i])-float(spin[i])*dt,TAU)
		wheels[i].position = p-Vector3.UP*length
		wheels[i].rotation = Vector3(angle[i],steering,0)
		struts[i].position = p
		struts[i].scale.y = maxf(.01,length)
	upside = upside+dt if pose.basis.y.y<.12 else 0.
	if occupied:
		charge = maxf(0.,charge-dt*(.04+.12*absf(drive)+(.02 if lamps else 0.)))
	cooldown = maxf(0.,cooldown-dt)
	if last_speed-v.length()>5. and cooldown==0.:
		wear = maxf(0.,wear-minf(15.,(last_speed-v.length()-5.)*3.))
		cooldown = 1.
	last_speed = v.length()
	for lamp in headlamps:
		lamp.visible = lamps and occupied and charge>0.
