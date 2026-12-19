extends RefCounted

const Explorer = preload("res://actors/player/explorer.gd")
const Stations = preload("res://world/landmarks.gd")
const Objective = preload("res://core/objective.gd")

var active := false
var clock := 0.
var reach_time := 0.
var canceled := false
var contact_error := INF
var grip := Vector3.ZERO
var stance := Vector3.ZERO
var facing := Vector3.ZERO
var hand_index := 1
var return_time := 0.

func focus(actor: Explorer, stations: Stations, objective: Objective, view: Vector3) -> bool:
	if not is_instance_valid(stations.module_mount) or not stations.module_mount.is_visible_in_tree() or not actor.is_on_floor() or actor.crouched:
		return false
	var origin := actor.global_position+Vector3.UP*1.18
	var offset := stations.target-origin
	if not objective.can_recover(offset.length(),offset.normalized().dot(view)>.47):
		return false
	var space := actor.get_world_3d().direct_space_state
	var target := PhysicsRayQueryParameters3D.create(origin,stations.target,32)
	target.collide_with_areas = true
	target.collide_with_bodies = false
	var hit := space.intersect_ray(target)
	if hit.is_empty() or hit.collider!=stations.module_area:
		return false
	var ray := PhysicsRayQueryParameters3D.create(origin+Vector3.UP*.3,stations.target,Explorer.SOLIDS)
	return space.intersect_ray(ray).is_empty()

func begin(actor: Explorer, stations: Stations) -> void:
	clock = 0.
	reach_time = 0.
	return_time = 0.
	active = true
	canceled = false
	contact_error = INF
	# Pick the closest actual handle. A short approach still uses the normal motor.
	var best := INF
	for item in stations.handles:
		var d := actor.global_position.distance_squared_to(item.origin)
		if d<best:
			best = d
			grip = item.origin
			facing = -item.basis.z
			hand_index = 1 if (grip-actor.global_position).dot(item.basis.x)>=0. else 0
			stance = grip-facing*.48-item.basis.x*(.19 if hand_index==1 else -.19)
			stance.y = stations.target.y-1.18

func cancel() -> void:
	if active:
		active = false
		canceled = true
		return_time = minf(.10,reach_time)
		reach_time = 0.

func release_hand(actor: Explorer, dt: float) -> void:
	if return_time<=0.:
		return
	return_time = maxf(0.,return_time-dt)
	actor.suit.hand(hand_index,grip,smoothstep(0.,.1,return_time))

func approach(actor: Explorer, dt: float) -> Vector3:
	clock += dt
	var to := stance-actor.global_position
	to.y = 0.
	if to.length()<=.044:
		return Vector3.ZERO
	return to.normalized()*clampf(to.length()*3.3,.12,.62)

func contact(actor: Explorer, dt: float) -> bool:
	if not active or not actor.is_on_floor() or actor.recovered or clock>1.8:
		cancel()
		return false
	actor.state = Explorer.State.REACH
	if actor.global_position.distance_to(stance)>.085:
		return false
	var yaw := atan2(-facing.x,-facing.z)
	actor.suit.rotation.y = rotate_toward(actor.suit.rotation.y,yaw,dt*10.)
	if absf(angle_difference(actor.suit.rotation.y,yaw))>.08:
		return false
	reach_time += dt
	var factor := smoothstep(0.,.32,reach_time)
	contact_error = actor.suit.hand(hand_index,grip,factor)
	if reach_time>=.32 and contact_error<.02:
		active = false
		return_time = .10
		return true
	return false
