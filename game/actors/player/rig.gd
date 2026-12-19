extends Node3D

const Route = preload("res://world/route.gd")
var extension := 3.6
var climbing := false
var climb_yaw := 0.
var climb_mix := 0.
var focus_lift := 0.
var low_offset := 0.
var yaw := Route.heading(Route.POINTS[1]-Route.POINTS[0])
var pitch := -.091
var camera := Camera3D.new()
var arm := SpringArm3D.new()

func _ready() -> void:
	add_child(arm)
	arm.add_child(camera)
	camera.fov = 68.
	camera.near = .12
	camera.far = 850.
	arm.spring_length = 3.6
	arm.margin = .13
	arm.collision_mask = 1 | 256 | 512
	var probe := SphereShape3D.new()
	probe.radius = .19
	arm.shape = probe
	camera.current = true

func turn(motion: Vector2) -> void:
	yaw = wrapf(yaw-motion.x,-PI,PI)
	pitch = clampf(pitch-motion.y,-1.134,.873)

func follow(at: Vector3,dt := 1./60.) -> void:
	var d := Route.flat(at).distance_to(Route.POINTS[Route.LAST])
	var facing := Vector3.FORWARD.rotated(Vector3.UP,yaw)
	var towards := at.direction_to(Route.point(Route.POINTS[Route.LAST]))
	focus_lift = smoothstep(5.2,1.1,d)*smoothstep(.1,.85,facing.dot(towards))
	# Orbit the camera independently of movement while descending a ladder.
	climb_mix = move_toward(climb_mix,1. if climbing else 0.,dt*2.5)
	var blend := smoothstep(0.,1.,climb_mix)
	var shown_yaw := lerp_angle(yaw,climb_yaw,blend)
	var shown_pitch := lerpf(maxf(pitch-.35*focus_lift,-1.134),-.12,blend)
	var pivot := at+Vector3.UP*(1.5+.28*focus_lift-low_offset-.18*blend)
	var shoulder := Vector3.RIGHT.rotated(Vector3.UP,shown_yaw)*lerpf(.94,.67,blend)
	var ray := PhysicsRayQueryParameters3D.create(pivot,pivot+shoulder*1.22,arm.collision_mask)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	var clearance := 1. if hit.is_empty() else clampf((pivot.distance_to(hit.position)-.23)/.94,0.,1.)
	position = pivot+shoulder*clearance
	rotation = Vector3(shown_pitch,shown_yaw,0)
	# The spring arm still handles near obstructions immediately. Limit the return rate.
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = arm.shape
	query.transform = Transform3D(Basis.IDENTITY,global_position)
	query.motion = global_basis.z*3.6
	query.collision_mask = arm.collision_mask
	var limit := get_world_3d().direct_space_state.cast_motion(query)[0]*3.6
	extension = minf(maxf(.1,limit),extension+dt*3.6/.22)
	arm.spring_length = extension

func direction(stick: Vector2) -> Vector3:
	return Vector3(stick.x,0,stick.y).rotated(Vector3.UP,yaw)
