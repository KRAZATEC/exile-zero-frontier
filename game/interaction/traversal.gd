extends RefCounted

# Only authored tags offer a traversal action. All path points are capsule feet.
const Explorer = preload("res://actors/player/explorer.gd")
var tag: Node3D
var active := false
var ladder := false
var reverse := false
var start := Vector3.ZERO
var finish := Vector3.ZERO
var mount := Vector3.ZERO
var rise := 0.
var duration := 0.
var progress := 0.
var rung := -1
var landed := false
var interrupted := false
var retreat := false
var entry := 0.

func focus(actor: Explorer, target: Node3D, facing: Vector3) -> String:
	if not is_instance_valid(target) or not target.is_inside_tree() or not actor.is_on_floor() or actor.crouched:
		return ""
	var p := target.to_local(actor.global_position)
	var kind: String = target.get_meta("traversal","")
	var height: float = target.get_meta("rise",0.)
	var align := facing.dot(-target.global_basis.z)
	if kind=="vault" and height>=.6 and height<=1.1 and absf(p.x)<float(target.get_meta("radius",2.66)) and absf(p.y)<.12 and p.z>.44 and p.z<1.85 and align>.45:
		return "Vault"
	if kind=="ladder" and absf(p.x)<1.15:
		if absf(p.y)<.12 and p.z>.27 and p.z<float(target.get_meta("approach",1.65)) and align>.38:
			return "Climb ladder"
		if absf(p.y-height)<.12 and p.z<.03 and p.z> -1.55 and align<-.38:
			return "Descend"
	return ""

func _point(t: float) -> Vector3:
	if ladder:
		# Mount from the ground, follow the rails, rise clear of the lip, then step onto the deck.
		if t<.16:
			return start.lerp(mount,smoothstep(0.,.16,t))
		if t<.82:
			return mount+Vector3.UP*((t-.16)/.66*(rise+.055))
		return (mount+Vector3.UP*(rise+.055)).lerp(finish,smoothstep(.82,1.,t))
	# Approach the same palm position from any allowed distance before transferring weight.
	var takeoff := tag.to_global(Vector3(tag.to_local(start).x,.006,.55))
	var a := start.lerp(takeoff,smoothstep(0.,.32,t))
	if t>=.32:
		a = takeoff.lerp(finish,smoothstep(.32,.86,t))
	a.y = start.y+(rise+.095)*smoothstep(.086,.35,t)*(1.-smoothstep(.70,1.,t))
	return a

func _floor_at(actor: Explorer, p: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(p+Vector3.UP*.08,p-Vector3.UP*.16,Explorer.SOLIDS)
	var hit := actor.get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.normal.y>.8

func begin(actor: Explorer, target: Node3D, facing: Vector3) -> bool:
	var option := focus(actor,target,facing)
	if active or option.is_empty():
		return false
	tag = target
	ladder = option!="Vault"
	reverse = option=="Descend"
	rise = tag.get_meta("rise")
	start = actor.global_position
	if ladder:
		mount = tag.to_global(Vector3(0,.006,.545))
		finish = tag.to_global(Vector3(0,rise+.009,-.74))
		if reverse:
			finish = start
			start = tag.to_global(Vector3(0,.009,.85))
		duration = 3.35*rise/3.3
	else:
		finish = tag.to_global(Vector3(tag.to_local(start).x,.01,-1.04))
		duration = .84 if rise<.9 else .99
	if not _floor_at(actor,start) or not _floor_at(actor,finish):
		return false
	var prev := start
	for i in range(1,49):
		var next := _point(i/48.)
		if actor.test_move(Transform3D(actor.global_basis,prev),next-prev):
			return false
		prev = next
	entry = 1. if reverse else 0.
	retreat = false
	active = true
	interrupted = false
	landed = false
	progress = 1. if reverse else 0.
	rung = -1
	actor.velocity = Vector3.ZERO
	actor.jump_buffer = 0.
	actor.grace = 0.
	actor.state = Explorer.State.LADDER if ladder else Explorer.State.VAULT
	actor.suit.release()
	return true

func abort(actor: Explorer) -> void:
	# A missing anchor or an unexpected solid releases the character into ordinary physics.
	interrupted = true
	_end(actor)

func _end(actor: Explorer) -> void:
	active = false
	retreat = false
	actor.suit.release()
	actor.state = Explorer.State.AIR
	actor.velocity = Vector3.ZERO

func tick(actor: Explorer, dt: float, climb: float, cancel: bool) -> bool:
	if not is_instance_valid(tag) or not tag.is_inside_tree() or not _floor_at(actor,finish) or not _floor_at(actor,start):
		abort(actor)
		return false
	if cancel:
		retreat = true
	var direction := 1.
	if retreat:
		direction = -1. if entry==0. else 1.
		if ladder:
			direction *= 3.4
	elif ladder:
		direction = climb
		if progress<.16:
			direction = -1. if reverse or climb<-.15 else 1.
		elif progress>.82:
			direction = 1. if not reverse or climb>.15 else -1.
		# Direction at the ends follows the last deliberate input.
		elif absf(climb)>.15:
			reverse = climb<0.
		if absf(climb)<.15:
			if reverse and progress<.17:
				direction = -1.
			elif not reverse and progress>.81:
				direction = 1.
			elif progress>=.16 and progress<=.82:
				direction = 0.
	progress = clampf(progress+dt*direction/duration,0.,1.)
	var motion := _point(progress)-actor.global_position
	if motion.length_squared()>.00000001:
		if actor.move_and_collide(motion):
			abort(actor)
			return false
	actor.suit.global_rotation.y = rotate_toward(actor.suit.global_rotation.y,tag.global_rotation.y,dt*10.)
	actor.suit.traverse(tag,progress,rise,ladder)
	var current := floori(clampf((progress-.16)/.66,0.,1.)*rise/.30)
	var sounded := ladder and current!=rung
	rung = current
	if progress<=0. or progress>=1.:
		interrupted = retreat or progress==entry
		landed = progress>=1. and not interrupted
		_end(actor)
	return sounded
