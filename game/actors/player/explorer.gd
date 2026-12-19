extends CharacterBody3D

const Route = preload("res://world/route.gd")
const Suit = preload("res://actors/player/suit.gd")
const RUN := 4.4
const SPRINT := 6.6
const STAND_HEIGHT := 1.82
const LOW_HEIGHT := 1.22
const STEP := .22
const SOLIDS := 1 | 256
enum State { GROUND, AIR, LAND, VAULT, LADDER, REACH }

var suit := Suit.new()
var spawn := Route.point(Route.POINTS[0]) + Vector3.UP * .04
var anchor := spawn
var capsule := CapsuleShape3D.new()
var hitbox := CollisionShape3D.new()
var crouched := false
var grace := 0.
var jump_buffer := 0.
var state := State.AIR
var heavy := false
var landing := 0.
var recovered := false
var step_offset := 0.

func _ready() -> void:
	position = spawn
	collision_layer = 2
	collision_mask = SOLIDS
	floor_snap_length = .25
	floor_max_angle = deg_to_rad(42)
	floor_constant_speed = true
	capsule.height = STAND_HEIGHT
	capsule.radius = .34
	hitbox.position.y = STAND_HEIGHT / 2
	hitbox.shape = capsule
	add_child(hitbox)
	add_child(suit)
	suit.rotation.y = Route.heading(Route.POINTS[1]-Route.POINTS[0])

func reset_at(at: Vector3, facing: float) -> void:
	position = at
	velocity = Vector3.ZERO
	suit.rotation.y = facing
	suit.release()
	step_offset = 0.
	landing = 0.
	jump_buffer = 0.
	grace = 0.
	state = State.AIR
	recovered = true

func _posture(low: bool) -> void:
	if low == crouched:
		return
	if not low and test_move(global_transform,Vector3.UP*(STAND_HEIGHT-LOW_HEIGHT)):
		return
	crouched = low
	capsule.height = LOW_HEIGHT if low else STAND_HEIGHT
	hitbox.position.y = capsule.height / 2

# Probe a riser, its tread, and the whole capsule above and in front.
func _step(forward: Vector3) -> void:
	var ahead := forward.normalized()*(capsule.radius+.025)+forward
	var space := get_world_3d().direct_space_state
	var near := global_position+Vector3.UP*.045
	var wall := space.intersect_ray(PhysicsRayQueryParameters3D.create(near,near+ahead,SOLIDS))
	if wall.is_empty() or absf(wall.normal.y)>.15:
		return
	var point := global_position+ahead
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(point+Vector3.UP*(STEP+.01),point,SOLIDS))
	if hit.is_empty() or hit.normal.y<cos(floor_max_angle):
		return
	var rise: float = hit.position.y-global_position.y
	if rise<.04 or rise>STEP+.001:
		return
	var lift := Vector3.UP*(rise+.003)
	if test_move(global_transform,lift) or test_move(global_transform.translated(lift),forward):
		return
	global_position += lift
	step_offset = minf(.22,step_offset+rise)

func tick(wish: Vector3, dt: float, fast: bool, low: bool, jump: bool, slow := false) -> bool:
	recovered = false
	if position.y < -12.:
		reset_at(anchor,suit.rotation.y)
		wish = Vector3.ZERO
		jump = false
	_posture(low)
	var speed := 1.5 if crouched else (2. if slow else SPRINT if fast else RUN)
	var horizontal := Vector3(velocity.x,0,velocity.z)
	var grounded := is_on_floor() and not recovered
	var accel := 16. if wish.length_squared()>.01 else 22.
	if not grounded:
		accel = 4.
	var target := wish.limit_length()*speed
	if grounded and not get_floor_normal().is_zero_approx():
		target = target.slide(get_floor_normal()).normalized()*target.length()
	horizontal = horizontal.move_toward(Vector3(target.x,0,target.z),accel*dt)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	grace = .09 if grounded else maxf(0.,grace-dt)
	jump_buffer = .11 if jump else maxf(0.,jump_buffer-dt)
	landing = maxf(0.,landing-dt)
	if grace>0. and jump_buffer>0. and not crouched:
		velocity.y = 5.4
		jump_buffer = 0.
		grace = 0.
	elif not grounded:
		velocity.y -= 18.*dt
	else:
		velocity.y = minf(0.,target.y)
		if horizontal.length_squared()>.02:
			_step(horizontal*dt)
	floor_snap_length = 0. if velocity.y>0. else .25
	var drop := -velocity.y
	move_and_slide()
	if is_on_floor():
		if not grounded and drop>1.4:
			heavy = drop>=7.
			landing = .26 if heavy else .14
		if get_platform_velocity().is_zero_approx():
			anchor = position
		state = State.LAND if landing>0. else State.GROUND
	else:
		state = State.AIR
	if horizontal.length_squared()>.01:
		suit.rotation.y = rotate_toward(suit.rotation.y,atan2(-horizontal.x,-horizontal.z),dt*deg_to_rad(540.))
	var travel := get_position_delta()-get_platform_velocity()*dt
	var speed_now := Vector2(travel.x,travel.z).length()/dt
	step_offset = move_toward(step_offset,0.,dt*1.6)
	suit.impact = landing/(.26 if heavy else .14)*(.15 if heavy else .075)
	suit.rise = velocity.y
	return suit.stride(speed_now,dt,crouched,is_on_floor())
